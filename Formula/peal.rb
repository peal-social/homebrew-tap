# frozen_string_literal: true

# Written by scripts/update.sh from the release's SHA256SUMS: do not edit.
class Peal < Formula
  desc "Command-line interface for Peal, the social media scheduling platform"
  homepage "https://peal.social/docs/developers/cli/"
  version "0.1.1"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^peal-cli-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  on_macos do
    on_arm do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.1/peal-darwin-arm64"
      sha256 "ac74a53c117ac87429e0e0bc3d105eeb67a9a5ed0ab7ed43c5b37e9a5d3eebdc"
    end
    on_intel do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.1/peal-darwin-x64"
      sha256 "cc13584e7dbdee2a2e97cb78e50a44bbcfe374af80df2dcf00dc3f267c0461fc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.1/peal-linux-arm64"
      sha256 "b106f7307b20f1f3c704c21f389a3f1cde950ed1672e25e497f60d0b59988886"
    end
    on_intel do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.1/peal-linux-x64"
      sha256 "7a7d80d81aeb28675b7406b11a0b28a5303b6ad60b3ec5bdb32aeacb7c3c2af2"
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
