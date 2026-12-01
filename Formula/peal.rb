# frozen_string_literal: true

# Written by scripts/update.sh from the release's SHA256SUMS: do not edit.
class Peal < Formula
  desc "Command-line interface for Peal, the social media scheduling platform"
  homepage "https://docs.peal.social/developers/cli"
  version "0.1.0"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^peal-cli-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  on_macos do
    on_arm do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.0/peal-darwin-arm64"
      sha256 "d23a5644bf764865d5de21a37909bdbbf497bcd5af7ec392fb8ab9c24fb800fa"
    end
    on_intel do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.0/peal-darwin-x64"
      sha256 "9297c2e057561d832e561da6a188497f304091fb03bc6d3b447b08c58386d783"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.0/peal-linux-arm64"
      sha256 "0d6f7f8c0dabc772cbd1f8a1320e191683a41fd1deedd4f3e03921fc89546da2"
    end
    on_intel do
      url "https://github.com/peal-social/peal/releases/download/peal-cli-v0.1.0/peal-linux-x64"
      sha256 "c1f7adcaee6926d808f00b0faaf3c0fd303e536a01bef9d16feb2b0091428771"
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
