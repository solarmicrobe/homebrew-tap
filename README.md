# Solarmicrobe Homebrew Tap

Homebrew formulas for Solarmicrobe-maintained forks and tools.

## ghq

This tap packages the Solarmicrobe fork of `ghq` from:

<https://github.com/solarmicrobe/ghq>

Install:

```sh
brew install solarmicrobe/tap/ghq
```

If Homebrew core's `ghq` formula is already installed, reinstall from this tap:

```sh
brew reinstall solarmicrobe/tap/ghq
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

`ghq@latest` is an alias for `ghq-latest`. Both formulas link normally and may replace
the Homebrew `ghq` command and its completion files. Installing or reinstalling a
channel selects that fork; it is not isolated as keg-only software. Both channels
can be installed, but only one owns the command link at a time.

To migrate an existing installation of the former keg-only rolling build:

```sh
brew update
brew reinstall solarmicrobe/tap/ghq@latest
```

To select an already-installed rolling channel explicitly:

```sh
brew unlink ghq ghq-latest
brew link --overwrite solarmicrobe/tap/ghq@latest
```

To switch back to an already-installed stable channel:

```sh
brew unlink ghq ghq-latest
brew link --overwrite solarmicrobe/tap/ghq
```

Upgrading or reinstalling either channel may relink it; select the desired channel
again after upgrading both. A separate executable earlier in PATH, such as
`~/go/bin/ghq`, still takes precedence. The tap does not change your shell's PATH.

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

## k8split

Install a prebuilt [k8split](https://github.com/solarmicrobe/k8split) binary
on Apple Silicon or Intel macOS, or on ARM64 or x86-64 Linux.

```sh
brew install solarmicrobe/tap/k8split
brew test solarmicrobe/tap/k8split
```

The formula installs the release binary directly. No Go toolchain is required.
