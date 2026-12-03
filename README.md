# Solarmicrobe Homebrew Tap

Homebrew formulas for Solarmicrobe-maintained forks and tools.

## ghq

This tap packages the Solarmicrobe fork of `ghq` from:

<https://github.com/solarmicrobe/ghq>

Install:

```sh
brew install solarmicrobe/tap/ghq
```

If Homebrew core's `ghq` formula is already installed, remove it first:

```sh
brew uninstall ghq
brew install solarmicrobe/tap/ghq
```

Upgrade after a new Solarmicrobe fork release:

```sh
brew update
brew upgrade solarmicrobe/tap/ghq
```

## Integration builds

`ghq` follows the latest stable tagged fork release. `ghq@latest` follows successful
builds of `integration/latest`, independently of stable releases:

```sh
brew install solarmicrobe/tap/ghq@latest
brew update
brew upgrade solarmicrobe/tap/ghq@latest
```

`ghq@latest` is an alias for the keg-only `ghq-latest` formula. It can coexist with
stable `ghq` without replacing its command. To run the integration build explicitly:

```sh
"$(brew --prefix ghq@latest)/bin/ghq" --version
```

Integration versions have the form `1.12.0-dev.RUN.ATTEMPT.gSHA`. Their archives are
replaced in the `integration-latest` GitHub prerelease; stable release archives are
not replaced. Each formula update has new SHA256 checksums and a build-specific
download URL. Old rolling formula revisions may no longer be downloadable after
the next integration build. Run `brew update` before installing or upgrading.

## Automatic updates

`Formula/ghq.rb` is updated by `.github/workflows/update-ghq-formula.yaml`.
The workflow accepts a `ghq_release` (stable) or `ghq_integration` (rolling) event from
`solarmicrobe/ghq`, downloads the release archives, computes Homebrew SHA-256
values, validates the formula, and commits the update.
It installs and tests each formula before pushing. Stable backfills and superseded
integration dispatches cannot downgrade the corresponding formula.

Manual update:

```sh
ruby scripts/update-ghq-formula.rb v1.12.0+ignore-host.symlink.1
brew audit --strict --formula solarmicrobe/tap/ghq
brew style solarmicrobe/tap/ghq
brew fetch --formula solarmicrobe/tap/ghq
```

For a rolling update, pass `integration-latest` and optionally the expected full
integration SHA. The updater verifies the release build manifest before writing
`Formula/ghq-latest.rb`, `Aliases/ghq@latest`, and `.github/ghq-latest.json`.
