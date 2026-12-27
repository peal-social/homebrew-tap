#!/bin/sh
# Writes Formula/peal.rb and bucket/peal.json for a release of the peal
# command line, from the release's SHA256SUMS on GitHub.
#
#   scripts/update.sh            the latest release (peal-cli-v*)
#   scripts/update.sh 0.2.0      that release
#
# PEAL_RELEASES_URL replaces https://github.com/peal-social/peal/releases
# for the download of SHA256SUMS (a fixture in the tests); the files written
# always name GitHub's addresses. It prints the version it wrote, and
# changes nothing when the files already name it.

set -eu

repository="peal-social/peal"
github="https://github.com/$repository/releases"
releases="${PEAL_RELEASES_URL:-$github}"
root="$(cd "$(dirname "$0")/.." && pwd)"

fail() {
  printf 'update: %s\n' "$*" >&2
  exit 1
}

version="${1:-}"
if [ -z "$version" ]; then
  # The repository's latest release is the command line's: the SDK's are
  # never marked latest.
  tag=$(gh release view --repo "$repository" --json tagName --jq .tagName) ||
    fail "could not read the latest release of $repository"
  case "$tag" in
    peal-cli-v*) version=${tag#peal-cli-v} ;;
    *) fail "the latest release of $repository is $tag, not the command line's" ;;
  esac
fi
version=${version#v}
printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$' ||
  fail "$version is not a version"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl --fail --silent --show-error --location --proto '=https,file' \
  --output "$work/SHA256SUMS" "$releases/download/peal-cli-v$version/SHA256SUMS" ||
  fail "could not download SHA256SUMS of peal-cli-v$version"

sum() {
  value=$(awk -v file="$1" '$2 == file || $2 == "*" file { print $1 }' "$work/SHA256SUMS")
  printf '%s\n' "$value" | grep -Eq '^[0-9a-f]{64}$' || fail "SHA256SUMS has no single checksum for $1"
  printf '%s' "$value"
}

darwin_arm64=$(sum peal-darwin-arm64)
darwin_x64=$(sum peal-darwin-x64)
linux_arm64=$(sum peal-linux-arm64)
linux_x64=$(sum peal-linux-x64)
windows_x64=$(sum peal-windows-x64.exe)
download="$github/download/peal-cli-v$version"

cat >"$work/peal.rb" <<EOF
# frozen_string_literal: true

# Written by scripts/update.sh from the release's SHA256SUMS: do not edit.
class Peal < Formula
  desc "Command-line interface for Peal, the social media scheduling platform"
  homepage "https://peal.social/docs/developers/cli/"
  version "$version"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^peal-cli-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  on_macos do
    on_arm do
      url "$download/peal-darwin-arm64"
      sha256 "$darwin_arm64"
    end
    on_intel do
      url "$download/peal-darwin-x64"
      sha256 "$darwin_x64"
    end
  end

  on_linux do
    on_arm do
      url "$download/peal-linux-arm64"
      sha256 "$linux_arm64"
    end
    on_intel do
      url "$download/peal-linux-x64"
      sha256 "$linux_x64"
    end
  end

  def install
    # The release's executables are bare files, downloaded without their mode.
    executable = Dir["peal-*"].fetch(0)
    chmod 0755, executable
    bin.install executable => "peal"
    generate_completions_from_executable(bin/"peal", "--completions")
  end

  test do
    assert_equal "peal v#{version}", shell_output("#{bin}/peal --version").strip
    assert_match "publishing", shell_output("#{bin}/peal --help")
  end
end
EOF

cat >"$work/peal.json" <<EOF
{
  "version": "$version",
  "description": "Command-line interface for Peal, the social media scheduling platform",
  "homepage": "https://peal.social/docs/developers/cli/",
  "license": "Apache-2.0",
  "architecture": {
    "64bit": {
      "url": "$download/peal-windows-x64.exe#/peal.exe",
      "hash": "$windows_x64"
    }
  },
  "bin": "peal.exe",
  "checkver": {
    "github": "https://github.com/$repository",
    "regex": "/releases/tag/peal-cli-v([\\\\d.]+)"
  },
  "autoupdate": {
    "architecture": {
      "64bit": {
        "url": "$github/download/peal-cli-v\$version/peal-windows-x64.exe#/peal.exe",
        "hash": {
          "url": "$github/download/peal-cli-v\$version/SHA256SUMS"
        }
      }
    }
  }
}
EOF

mkdir -p "$root/Formula" "$root/bucket"
if cmp -s "$work/peal.rb" "$root/Formula/peal.rb" &&
  cmp -s "$work/peal.json" "$root/bucket/peal.json"; then
  printf 'Formula/peal.rb and bucket/peal.json name %s already\n' "$version" >&2
else
  cp "$work/peal.rb" "$root/Formula/peal.rb"
  cp "$work/peal.json" "$root/bucket/peal.json"
  printf 'Wrote Formula/peal.rb and bucket/peal.json for %s\n' "$version" >&2
fi
printf '%s\n' "$version"
