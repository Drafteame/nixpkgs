#!/usr/bin/env bash
# Packages the latest release of a Drafteame CLI (draft or draft-deploy):
# updates the version and the four tarball hashes in nix/packages/<name>.nix and
# expectedVersion in nix/checks/<name>.nix, builds the package and its check, and
# opens (or updates) the PR "deps: bump <name> to X.Y.Z". It never merges.
#
# Usage: bump-draft.sh draft|draft-deploy
#
# Environment:
#   GH_TOKEN        token that opens the PR (a PAT, so the PR's CI runs)
#   GIT_USER_NAME / GIT_USER_EMAIL   identity of the bump commit
#   BUMP_BRANCH     branch of the bump PR (default chore/bump-<name>)
#   DRY_RUN         "true": update and verify in the working tree, push nothing
set -euo pipefail

NAME="${1:-}"
case "$NAME" in
  draft | draft-deploy) ;;
  *)
    echo "usage: $0 draft|draft-deploy" >&2
    exit 2
    ;;
esac
REPO="Drafteame/$NAME"
BRANCH="${BUMP_BRANCH:-chore/bump-$NAME}"
DRY_RUN="${DRY_RUN:-false}"
PKG="nix/packages/$NAME.nix"
CHECK="nix/checks/$NAME.nix"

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
# A package that main does not carry yet (it is added by its own PR) is left alone.
if ! git cat-file -e "origin/main:$PKG" 2>/dev/null; then
  echo "$PKG is not on main yet: nothing to bump for $NAME"
  exit 0
fi
tag="$(gh release view --repo "$REPO" --json tagName --jq .tagName)" || die "cannot read the latest release of $REPO"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "unexpected release tag: $tag"
latest="${tag#v}"
current="$(version_in origin/main)"
echo "packaged: $current, latest release: $latest"

if [[ "$current" == "$latest" || "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -1)" != "$latest" ]]; then
  echo "$NAME $current is up to date (latest release $latest)"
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
    echo "PR #$pr_number already bumps $NAME to $latest"
    exit 0
  fi
fi

git checkout --quiet -B "$BRANCH" origin/main

checksums="$(gh release download "$tag" --repo "$REPO" --pattern checksums.txt --output -)" || die "cannot download checksums.txt of $tag"
for suffix in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64; do
  hex="$(awk -v f="${NAME}_${suffix}_${latest}.tar.gz" '$2 == f { print $1 }' <<<"$checksums")"
  [[ "$hex" =~ ^[0-9a-f]{64}$ ]] || die "no sha256 for ${NAME}_${suffix}_${latest}.tar.gz in checksums.txt"
  sri="$(nix hash convert --hash-algo sha256 --to sri "$hex")" || die "nix hash convert failed for $suffix"
  subst "$PKG" "(suffix = \"${suffix}\";\n\s*hash = \")[^\"]*(\";)" "\\g<1>${sri}\\g<2>"
done
subst "$PKG" '^(  version = ")[0-9.]+(";)$' "\\g<1>${latest}\\g<2>"
subst "$CHECK" '^(  expectedVersion = ")[0-9.]+(";)$' "\\g<1>${latest}\\g<2>"

system="$(nix eval --impure --raw --expr builtins.currentSystem)" || die "cannot read the current system"
out="$(nix build ".#$NAME" --no-link --print-out-paths)" || die "nix build .#$NAME failed"
got="$("$out/bin/$NAME" --version 2>&1)" || die "$NAME --version failed"
[[ "$got" == *"$NAME version ${latest}"* ]] || die "$NAME --version printed '$got', expected $latest"
echo "$NAME --version: $got"
nix build ".#checks.${system}.$NAME" --no-link || die "nix build of the $NAME check failed"

if [[ "$DRY_RUN" == "true" ]]; then
  git --no-pager diff --stat
  echo "dry run: nothing committed or pushed"
  exit 0
fi

[[ -n "${GIT_USER_NAME:-}" && -n "${GIT_USER_EMAIL:-}" ]] || die "GIT_USER_NAME and GIT_USER_EMAIL are required"
git add "$PKG" "$CHECK"
git -c user.name="$GIT_USER_NAME" -c user.email="$GIT_USER_EMAIL" commit --quiet -m "deps: bump $NAME to ${latest}"
if [[ -n "$remote_sha" ]]; then
  git push --force-with-lease="${BRANCH}:${remote_sha}" origin "$BRANCH"
else
  git push origin "$BRANCH"
fi

title="deps: bump $NAME to ${latest}"
body_file="$(mktemp)"
cat >"$body_file" <<BODY
## Description

Bumps the packaged \`$NAME\` CLI from ${current} to ${latest} (\`nix/packages/draft.nix\`: version and the four tarball hashes from \`checksums.txt\` of https://github.com/${REPO}/releases/tag/${tag}; \`nix/checks/draft.nix\`: \`expectedVersion\`).

## Task Context

### What is the current behavior?

\`main\` packages $NAME ${current}, so everything that installs $NAME through this flake gets an older CLI than the latest release.

### What is the new behavior?

\`main\` packages $NAME ${latest}.

### Additional Context

Opened by \`.github/workflows/bump-draft.yml\`. On ${system}, \`nix build .#$NAME\` printed \`${got}\` and \`nix build .#checks.${system}.$NAME\` passed.
BODY

if [[ -n "$pr_number" ]]; then
  gh pr edit "$pr_number" --title "$title" --body-file "$body_file"
  echo "updated PR #$pr_number"
else
  gh pr create --base main --head "$BRANCH" --title "$title" --body-file "$body_file"
fi
