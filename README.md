# Peal's Homebrew tap and Scoop bucket

The `peal` command line of [Peal](https://peal.social), the social media
scheduling platform, for Homebrew (macOS and Linux) and Scoop (Windows).

```sh
brew install peal-social/tap/peal
```

```powershell
scoop bucket add peal https://github.com/peal-social/homebrew-tap
scoop install peal/peal
```

`brew upgrade peal` and `scoop update peal` take the next release. How to
sign in and every command are in the
[docs](https://docs.peal.social/developers/cli); other ways to install it
(an install script, npm, a container image) are on the same page.

## What is here

- `Formula/peal.rb`: the formula. It installs the executable of the
  [release](https://github.com/peal-social/peal/releases/latest) for your
  system, checked against the release's SHA-256 checksum, and the shell
  completions for bash, zsh and fish.
- `bucket/peal.json`: the Scoop manifest, for Windows x64.
- `scripts/update.sh`: writes both from a release's `SHA256SUMS`. Never
  edit the two files by hand.
- `.github/workflows/update.yml`: runs the script when Peal's release
  workflow asks (with the version it released) and every hour, tests the
  files on macOS, Linux and Windows (`test.yml`), and commits them.

Each executable also has a provenance attestation from Peal's release
workflow:

```sh
gh attestation verify "$(brew --prefix)/bin/peal" --repo peal-social/peal
```

## Licence

Apache-2.0, in [`LICENSE`](LICENSE), as Peal itself.
