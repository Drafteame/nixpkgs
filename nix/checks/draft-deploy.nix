{ pkgs, self' }:

let
  draft-deploy = self'.packages.draft-deploy;
  expectedVersion = "0.18.0";
in
pkgs.runCommand "test-draft-deploy"
{
  nativeBuildInputs = [ draft-deploy ];
  meta.description = "Smoke tests for the draft-deploy derivation";
} ''
  set -euo pipefail
  export HOME=$TMPDIR

  echo "==> draft-deploy on PATH"
  command -v draft-deploy

  echo "==> draft-deploy --version matches pin (${expectedVersion})"
  version=$(draft-deploy --version 2>&1)
  echo "    got: $version"
  [[ "$version" == "draft-deploy version ${expectedVersion}"* ]] || {
    echo "ERROR: expected ${expectedVersion}, got: $version"
    exit 1
  }

  echo "==> draft-deploy --help lists the deploy commands"
  help_output=$(draft-deploy --help 2>&1)
  for cmd in deploy plan prepare status; do
    [[ "$help_output" == *"$cmd"* ]] || {
      echo "ERROR: draft-deploy --help does not list $cmd"
      exit 1
    }
  done

  touch $out
''
