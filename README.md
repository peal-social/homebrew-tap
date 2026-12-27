<p align="center">
  <img src="https://raw.githubusercontent.com/peal-social/peal/main/.github/logo/peal-mark.svg" alt="Peal" width="64" height="64" />
</p>

<h1 align="center">Peal's Homebrew tap and Scoop bucket</h1>

The formula and manifest that install `peal`, the command line of [Peal](https://peal.social), with Homebrew on macOS and Linux or Scoop on Windows.

**This tap installs `peal` 0.1.1, which doesn't work with the current Peal API.** You can't sign in with it or run commands against Peal Cloud. Install the current command line from npm:

```sh
npm install -g @peal-social/cli
```

If you installed `peal` from this tap, remove it first so your terminal doesn't pick up the old one:

```sh
brew uninstall peal      # macOS and Linux
scoop uninstall peal     # Windows
```

Then create an API key in **Settings > API Keys** and check that it works. `--key` is your workspace ID, from **Settings > General**:

```sh
export PEAL_API_KEY="peal_sk_..."
peal workspace-connections get --key ws_northstar
```

The [command line docs](https://peal.social/docs/developers/cli/) cover the rest.

## Install from this tap

```sh
brew install peal-social/tap/peal
```

```powershell
scoop bucket add peal https://github.com/peal-social/homebrew-tap
scoop install peal/peal
```

| System  | Architectures | Installs with |
| ------- | ------------- | ------------- |
| macOS   | arm64, x64    | Homebrew      |
| Linux   | arm64, x64    | Homebrew      |
| Windows | x64           | Scoop         |

Homebrew and Scoop check each download against the SHA-256 checksum in this repository. Homebrew also installs shell completions for bash, zsh, and fish.

To check that Peal's release workflow built the executable you have, use the [GitHub CLI](https://cli.github.com):

```sh
gh attestation verify "$(brew --prefix)/bin/peal" --repo peal-social/peal
```

## How the files are made

`scripts/update.sh` writes `Formula/peal.rb` and `bucket/peal.json` from the `SHA256SUMS` file of a `peal-cli-v*` release. Don't edit those two files by hand. Change the script instead, then run its tests:

```sh
sh scripts/update-test.sh
```

The [update workflow](https://github.com/peal-social/homebrew-tap/blob/main/.github/workflows/update.yml) runs the script every hour, tests the result on macOS, Linux, and Windows, and commits it if something changed. It looks for `peal-cli-v*` releases, and 0.1.1 is the last one. Newer versions of the command line are published on npm only.

## Help and security

[Open an issue in the main repository](https://github.com/peal-social/peal/issues) for a problem with this tap or the command line. Report a security problem to [security@peal.social](mailto:security@peal.social), never in a public issue.

## Licence

The files in this repository are [Apache-2.0](LICENSE). The current command line is [AGPL-3.0-only](https://github.com/peal-social/peal/blob/main/packages/cli/LICENSE). Version 0.1.1 was released under Apache-2.0.
