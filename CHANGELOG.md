## v0.6.2 (2026-12-10)


- deps: upgrade nix packages to latest releases (#14)
- * deps(ejson): bump ejson to 1.7.0
- Update the pinned release and refresh the four platform hashes.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(go): bump go to 1.27.5
- Update the pinned Go release, refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(mockery): bump mockery to 3.9.2
- Update the pinned mockery release, refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(node): bump node to 24.23.0
- Update the pinned Node 24 LTS release, refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(npm): bump npm to 11.21.3
- Track the npm version bundled in Node 24.23.0 and update the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(pkl): bump pkl to 0.33.1 and drop x86_64-darwin
- pkl 0.33.0 stopped shipping the macos-amd64 binary, so the x86_64-darwin entry is removed. Intel Macs no longer get pkl from this flake. Refresh the remaining three platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(pnpm): bump pnpm to 12.26.0
- Update the pinned pnpm release, refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(python): bump python to 3.14.10
- Update the pinned python-build-standalone release (20261201), refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps(terraform): bump terraform to 1.17.3
- Update the pinned Terraform release, refresh the four platform hashes and the expectedVersion check.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * docs: update package versions in README
- Refresh the version column of the available packages table to match the pins.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Haiku 5.5 <noreply@anthropic.com>

## v0.6.1 (2026-12-04)


- chore: [DEV-982] bump terraform to 1.15.9 (#12)

## v0.6.0 (2026-12-03)


- feat: [DEV-965] add the terraform release binary (#11)

## v0.5.0 (2026-11-30)


- feat: [DEV-903] add draft and modcheck release binaries (#10)
- Co-authored-by: Claude Opus 5.5 <noreply@anthropic.com>
- ci: [DEV-894] update flake.lock weekly with update-flake-lock (#9)
- * ci: [DEV-894] update flake.lock weekly with update-flake-lock
- Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
- * ci: [DEV-894] drop the CI re-open note from the flake.lock PR body
- The action's default body says CI only runs after re-opening the PR, which
does not apply when the PR is opened with ACCESS_TOKEN.
- Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Opus 5.5 <noreply@anthropic.com>

## v0.4.0 (2026-11-17)


- feat: add the pinned goimports-reviser 3.13.2 release package [DEV-781] (#8)
- * feat(goimports-reviser): add the pinned 3.13.2 release package
- * style(goimports-reviser): format the check with nixpkgs-fmt

## v0.3.1 (2026-11-06)


- deps: pin node to 24.22.2 LTS and python to 3.14.9 (#7)
- * deps: pin node to 24.22.2 LTS and npm to 11.19.1
- Serverless Framework v3 depends on aws-sdk v2, which never consumes the
HTTP response on Node 26, so every sls call to AWS hangs. Node 24 is
also what backend-ci already uses in CI.
- Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
- * docs: explain the node 24 pin without a migration note
- * deps: pin python to 3.14.9
- 3.15 is too recent for the ecosystem: several dependencies of the
deploy scripts have no 3.15 wheels yet, so uv builds them from source
in every shell. 3.14 is also what CI runs. Same python-build-standalone
release (20261021), only the version and hashes change.
- Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Fable 5.1 <noreply@anthropic.com>

## v0.3.0 (2026-10-23)


- feat: add node, npm and pnpm derivations (#6)
- * deps: bump go to 1.27.3
- Update the pinned Go toolchain from 1.27.0 to 1.27.3 for all four
supported systems and refresh the platform SRI hashes from the official
go.dev release tarballs. The smoke check's expectedVersion follows the pin.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * deps: bump ejson, go-migrate, mockery, pkl and python to latest
- Update ejson to 1.6.0, go-migrate to 4.20.1, mockery to 3.8.1, pkl to
0.32.2 and python to 3.15.1 (python-build-standalone 20261021). Platform
hashes are refreshed from the upstream release assets.
- The python smoke check now derives its sys.version_info assertion from
expectedVersion instead of a hardcoded tuple, so future bumps need one edit.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- * feat: add node, npm and pnpm derivations
- Add a node derivation pinned to 26.12.1 from the official nodejs.org
release tarballs for the four supported systems. It ships the runtime
only: the bundled npm, npx and corepack are removed so the package
managers stay optional.
- Add npm (the copy bundled in the pinned node release) and pnpm (the
official standalone release binary) as separate packages. Their global
installs live outside the nix store: npm defaults its prefix to
$HOME/.npm-global through a builtin npmrc, and pnpm defaults PNPM_HOME
to $HOME/.pnpm-global. Both can be overridden through their usual
environment variables and ship a setup hook that puts the global bin
directory on PATH.
- Each package has a smoke check that installs a real global package and
verifies the location, the override and the PATH hook. README documents
usage and the bump procedure.
- Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Haiku 5.5 <noreply@anthropic.com>

## v0.2.0 (2026-10-23)


- feat: add golangci-lint and staticcheck derivations pinned to 2.15.0 and 2026.2.2 (#5)

## v0.1.0 (2026-08-25)


- feat: add mockery derivation pinned to v3.7.4 (#4)
- nixpkgs' go-mockery is still on the v2 line, even on unstable. Ship a
custom derivation that fetches the official vektra/mockery v3.7.4
release binaries for all four supported systems, following the same
prebuilt-binary pattern as ejson and go-migrate.
- The smoke test asserts the version pin, checks that the v3 command set
is present (guards against a v2 binary), scaffolds a config with
`mockery init`, and generates a mock for a local Go interface that must
compile. It uses the matryer template so the generated code stays
dependency-free and the compile step works inside the offline sandbox.
- Co-authored-by: Claude Opus 5 (1M context) <noreply@anthropic.com>

## v0.0.3 (2026-08-24)


- deps: bump ejson to 1.5.5, go to 1.27.0 and pkl to 0.32.1 (#3)
- * deps: bump ejson to 1.5.5, go to 1.27.0 and pkl to 0.32.1
- Refresh the pinned upstream binary releases for three derivations, with
platform hashes prefetched from the real release URLs for all four
supported systems. go-migrate is already at its latest release (4.19.1)
and is left untouched.
- Version assertions in the go and pkl checks and the README package table
are updated to match. The ejson check is version-agnostic so it needs no
change.
- Co-Authored-By: Claude Opus 5 (1M context) <noreply@anthropic.com>
- * chore: update flake.lock
- ---------
- Co-authored-by: Claude Opus 5 (1M context) <noreply@anthropic.com>

## v0.0.2 (2026-07-03)


- chore: replace backend-ci input with local ci-release shell (#2)
- * chore: replace backend-ci input with local ci-release shell
- * chore: save
- * fix(ci): exclude CHANGELOG.md from markdownlint CLI glob
- CHANGELOG.md is auto-generated by commitizen and does not follow
markdownlint rules. It was already in .markdownlintignore but that
file is not applied to explicit CLI globs.
- Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Opus 4.6 <noreply@anthropic.com>

## v0.0.1 (2026-06-15)


- chore: bootstrap nix project with flake-parts, tests, and CI (#1)
- * chore: bootstrap nix project with flake-parts, tests, and CI
- Initial setup of the nixpkgs repository:
- - flake.nix wired through flake-parts with nix/overlays, nix/packages,
  nix/checks, and nix/shells modules
- Five package derivations (ejson 1.5.4, go 1.26.4, go-migrate 4.19.1,
  pkl 0.31.1, python 3.14.5+20260602) pinned to upstream binary releases
  across aarch64-darwin, x86_64-darwin, aarch64-linux, x86_64-linux
- Smoke-test derivation per package under nix/checks (binary on PATH,
  version match, one functional assertion: ejson encrypt/decrypt round
  trip, go build of stdlib-only program, migrate -help, pkl eval,
  python stdlib + script execution)
- Dev shell with nixpkgs-fmt, statix, deadnix, shellcheck, shfmt,
  yamllint, markdownlint-cli2, gitleaks, commitizen, pre-commit; ci-deploy
  re-exported from backend-ci v0.8.0 for the release workflow
- pre-commit hooks for all linters + commitizen commit-msg check
- pull_request workflow: cz commit/title check, full linter sweep,
  nix flake check over every test derivation
- release workflow: cz bump with backend-ci ci-deploy shell,
  softprops/action-gh-release publish, floating v<major> tag update
- Both workflows on blacksmith-2vcpu-ubuntu-2204 with
  useblacksmith/checkout@v1, reusing Drafteame/backend-ci composite
  actions (configure-nix, save-nix-cache, cz-bump) pinned to v0.8.0
- Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
- * fix(ci): check out private backend-ci into workspace for action access
- This repo is public; the auto-injected GITHUB_TOKEN cannot resolve
composite actions from the private Drafteame/backend-ci. Workflow runs
failed at action resolution with:
-   Unable to resolve action 'drafteame/backend-ci', not found
- Fix: check out backend-ci into .backend-ci/ using ACCESS_TOKEN and
reference its actions via local paths (./.backend-ci/.github/actions/...)
instead of org/repo@ref.
- Side-effects:
- - .yamllint.yaml and .markdownlintignore exclude .backend-ci/ so the
  checkout doesn't get linted as part of this repo.
- statix runs with --ignore '.backend-ci/**'; deadnix is scoped to
  explicit paths (flake.nix nix) since neither accepts multiple
  positional targets the same way.
- The git URL rewrite step stays in place so Nix's flake fetcher can
still resolve the backend-ci flake input over HTTPS+token at eval time
(local dev keeps using the git+ssh URL).
- Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
- * fix(checks): replace echo|grep -q with bash builtins to avoid SIGPIPE
- ejson test failed on x86_64-linux with exit 141 (SIGPIPE). Root cause:
-   echo "$decrypted" | grep -q '"value": "hello"'
- With `set -o pipefail`, `grep -q` closes its stdin on the first match
while `echo` is still writing — `echo` gets SIGPIPE and the pipeline
exits 141. Manifests in the Linux sandbox but not on darwin due to
buffering/timing differences.
- All five tests had this pattern (version check + functional assertion).
Switched to bash builtins:
-   [[ "$var" == *"substring"* ]]
  [[ "$var" =~ regex ]]
- No pipe, no SIGPIPE, no pipefail interaction. Equivalent matching
semantics. Also captured `migrate -help` output to a variable first so
its `| grep -q "Usage"` pattern doesn't fall into the same trap.
- Also fix markdownlint picking up .backend-ci/ — `.markdownlintignore`
is not applied to paths matched by explicit CLI globs, so add a
negation glob `'!.backend-ci/**'` to the workflow invocation.
- Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
- ---------
- Co-authored-by: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
- chore: seed repository
