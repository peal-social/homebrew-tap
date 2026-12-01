#!/bin/sh
# Runs scripts/update.sh against a fixture release on disk (file:// URLs)
# in a copy of the tap: the files it writes name the release's addresses
# and checksums, a second run changes nothing, and a release missing an
# executable or a bad version writes nothing.
#
#   sh scripts/update-test.sh

set -eu

tap="$(cd "$(dirname "$0")/.." && pwd)"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

pass() { printf 'ok - %s\n' "$1"; }
flunk() {
  printf 'not ok - %s\n' "$1"
  failures=$((failures + 1))
}

mkdir -p "$work/tap/scripts"
cp "$tap/scripts/update.sh" "$work/tap/scripts/"

release="$work/releases/download/peal-cli-v9.9.9"
mkdir -p "$release" "$work/releases/download/peal-cli-v9.9.8"
n=1
for asset in peal-darwin-arm64 peal-darwin-x64 peal-linux-arm64 peal-linux-x64 peal-windows-x64.exe; do
  printf '%064d  %s\n' "$n" "$asset" >>"$release/SHA256SUMS"
  n=$((n + 1))
done
grep -v windows "$release/SHA256SUMS" >"$work/releases/download/peal-cli-v9.9.8/SHA256SUMS"

export PEAL_RELEASES_URL="file://$work/releases"

if sh "$work/tap/scripts/update.sh" 9.9.9 >"$work/out" 2>&1; then
  formula="$work/tap/Formula/peal.rb"
  manifest="$work/tap/bucket/peal.json"
  if grep -qF 'version "9.9.9"' "$formula" &&
    grep -qF 'url "https://github.com/peal-social/peal/releases/download/peal-cli-v9.9.9/peal-linux-x64"' "$formula" &&
    grep -qF "sha256 \"$(printf '%064d' 4)\"" "$formula" &&
    grep -qF '"hash": "0000000000000000000000000000000000000000000000000000000000000005"' "$manifest" &&
    grep -qF '"url": "https://github.com/peal-social/peal/releases/download/peal-cli-v9.9.9/peal-windows-x64.exe#/peal.exe"' "$manifest"; then
    pass "writes the formula and the manifest for a release"
  else
    flunk "writes the formula and the manifest for a release"
  fi
else
  flunk "writes the formula and the manifest for a release (exit $?)"
  cat "$work/out"
fi

cp "$work/tap/Formula/peal.rb" "$work/before.rb"
if sh "$work/tap/scripts/update.sh" v9.9.9 >"$work/out" 2>&1 &&
  grep -qF "name 9.9.9 already" "$work/out" &&
  cmp -s "$work/before.rb" "$work/tap/Formula/peal.rb"; then
  pass "a second run changes nothing"
else
  flunk "a second run changes nothing"
fi

if ! sh "$work/tap/scripts/update.sh" 9.9.8 >"$work/out" 2>&1 &&
  grep -qF "no single checksum for peal-windows-x64.exe" "$work/out" &&
  cmp -s "$work/before.rb" "$work/tap/Formula/peal.rb"; then
  pass "a release missing an executable writes nothing"
else
  flunk "a release missing an executable writes nothing"
fi

if ! sh "$work/tap/scripts/update.sh" "1.0; x" >"$work/out" 2>&1 &&
  grep -qF "is not a version" "$work/out"; then
  pass "a version that is not one is refused"
else
  flunk "a version that is not one is refused"
fi

if [ "$failures" -ne 0 ]; then
  printf '%s failed\n' "$failures"
  exit 1
fi
printf 'every case passed\n'
