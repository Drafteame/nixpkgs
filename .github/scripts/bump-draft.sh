#!/usr/bin/env bash
# Packages the latest release of Drafteame/draft: updates the version and the
# four tarball hashes in nix/packages/draft.nix and expectedVersion in
# nix/checks/draft.nix, builds the package and its check, and opens (or
# updates) the PR "deps: bump draft to X.Y.Z". It never merges.
#
# Environment:
#   GH_TOKEN        token that opens the PR (a PAT, so the PR's CI runs)
#   GIT_USER_NAME / GIT_USER_EMAIL   identity of the bump commit
#   BUMP_BRANCH     branch of the bump PR (default chore/bump-draft)
#   DRY_RUN         "true": update and verify in the working tree, push nothing
set -euo pipefail

REPO="Drafteame/draft"
BRANCH="${BUMP_BRANCH:-chore/bump-draft}"
DRY_RUN="${DRY_RUN:-false}"
PKG="nix/packages/draft.nix"
CHECK="nix/checks/draft.nix"

die() {
  echo "::error::$*" >&2
  exit 1
}

# subst FILE REGEX REPLACEMENT: replaces exactly one multiline match.
subst() {
  python3 - "$1" "$2" "$3" <<'PY'
import re, sys
path, pattern, repl = sys.argv[1:4]
text = open(path).read()
new, n = re.subn(pattern, repl, text, flags=re.M)
if n != 1:
    sys.exit(f"{path}: expected one match for {pattern!r}, got {n}")
open(path, "w").write(new)
PY
}

version_in() {
  local v
  v="$(git show "$1:$PKG" | sed -n 's/^  version = "\([0-9][0-9.]*\)";$/\1/p')"
  [[ "$(wc -l <<<"$v")" -eq 1 && -n "$v" ]] || die "cannot read the version of $PKG at $1"
  echo "$v"
}

git fetch --quiet origin main
tag="$(gh release view --repo "$REPO" --json tagName --jq .tagName)" || die "cannot read the latest release of $REPO"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "unexpected release tag: $tag"
latest="${tag#v}"
current="$(version_in origin/main)"
echo "packaged: $current, latest release: $latest"

if [[ "$current" == "$latest" || "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -1)" != "$latest" ]]; then
  echo "draft $current is up to date (latest release $latest)"
  exit 0
fi

# The bump branch may already carry a PR: reuse it, or leave it when it is current.
remote_sha=""
if ls_out="$(git ls-remote --heads origin "refs/heads/$BRANCH")"; then
  remote_sha="${ls_out%%[[:space:]]*}"
else
  die "git ls-remote failed"
fi
pr_number="$(gh pr list --head "$BRANCH" --state open --json number --jq '.[0].number // empty')" || die "cannot list PRs"
if [[ -n "$remote_sha" ]]; then
  git fetch --quiet origin "$BRANCH"
  if [[ -n "$pr_number" && "$(version_in FETCH_HEAD)" == "$latest" ]]; then
    echo "PR #$pr_number already bumps draft to $latest"
    exit 0
  fi
fi

git checkout --quiet -B "$BRANCH" origin/main

checksums="$(gh release download "$tag" --repo "$REPO" --pattern checksums.txt --output -)" || die "cannot download checksums.txt of $tag"
for suffix in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64; do
  hex="$(awk -v f="draft_${suffix}_${latest}.tar.gz" '$2 == f { print $1 }' <<<"$checksums")"
  [[ "$hex" =~ ^[0-9a-f]{64}$ ]] || die "no sha256 for draft_${suffix}_${latest}.tar.gz in checksums.txt"
  sri="$(nix hash convert --hash-algo sha256 --to sri "$hex")" || die "nix hash convert failed for $suffix"
  subst "$PKG" "(suffix = \"${suffix}\";\n\s*hash = \")[^\"]*(\";)" "\\g<1>${sri}\\g<2>"
done
subst "$PKG" '^(  version = ")[0-9.]+(";)$' "\\g<1>${latest}\\g<2>"
subst "$CHECK" '^(  expectedVersion = ")[0-9.]+(";)$' "\\g<1>${latest}\\g<2>"

system="$(nix eval --impure --raw --expr builtins.currentSystem)" || die "cannot read the current system"
out="$(nix build .#draft --no-link --print-out-paths)" || die "nix build .#draft failed"
got="$("$out/bin/draft" --version 2>&1)" || die "draft --version failed"
[[ "$got" == *"draft version ${latest}" ]] || die "draft --version printed '$got', expected $latest"
echo "draft --version: $got"
nix build ".#checks.${system}.draft" --no-link || die "nix build of the draft check failed"

if [[ "$DRY_RUN" == "true" ]]; then
  git --no-pager diff --stat
  echo "dry run: nothing committed or pushed"
  exit 0
fi

[[ -n "${GIT_USER_NAME:-}" && -n "${GIT_USER_EMAIL:-}" ]] || die "GIT_USER_NAME and GIT_USER_EMAIL are required"
git add "$PKG" "$CHECK"
git -c user.name="$GIT_USER_NAME" -c user.email="$GIT_USER_EMAIL" commit --quiet -m "deps: bump draft to ${latest}"
if [[ -n "$remote_sha" ]]; then
  git push --force-with-lease="${BRANCH}:${remote_sha}" origin "$BRANCH"
else
  git push origin "$BRANCH"
fi

title="deps: bump draft to ${latest}"
body_file="$(mktemp)"
cat >"$body_file" <<BODY
## Description

Bumps the packaged \`draft\` CLI from ${current} to ${latest} (\`nix/packages/draft.nix\`: version and the four tarball hashes from \`checksums.txt\` of https://github.com/${REPO}/releases/tag/${tag}; \`nix/checks/draft.nix\`: \`expectedVersion\`).

## Task Context

### What is the current behavior?

\`main\` packages draft ${current}, so everything that installs draft through this flake gets an older CLI than the latest release.

### What is the new behavior?

\`main\` packages draft ${latest}.

### Additional Context

Opened by \`.github/workflows/bump-draft.yml\`. On ${system}, \`nix build .#draft\` printed \`${got}\` and \`nix build .#checks.${system}.draft\` passed.
BODY

if [[ -n "$pr_number" ]]; then
  gh pr edit "$pr_number" --title "$title" --body-file "$body_file"
  echo "updated PR #$pr_number"
else
  gh pr create --base main --head "$BRANCH" --title "$title" --body-file "$body_file"
fi
