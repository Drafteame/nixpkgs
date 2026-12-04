{ pkgs, self' }:

let
  terraform = self'.packages.terraform;
  expectedVersion = "1.15.9";
in
pkgs.runCommand "test-terraform"
{
  nativeBuildInputs = [ terraform ];
  meta.description = "Smoke tests for the terraform derivation";
} ''
  set -euo pipefail
  export HOME=$TMPDIR
  export CHECKPOINT_DISABLE=1

  echo "==> terraform on PATH"
  command -v terraform

  echo "==> terraform version matches pin (${expectedVersion})"
  version=$(terraform version | head -n1)
  echo "    got: $version"
  [[ "$version" == "Terraform v${expectedVersion}" ]] || {
    echo "ERROR: expected ${expectedVersion}, got: $version"
    exit 1
  }

  mkdir "$TMPDIR/config"
  cd "$TMPDIR/config"
  cat > main.tf <<'EOF'
  variable "name" {
    type    = string
    default = "world"
  }

  output "greeting" {
    value = var.name
  }
  EOF

  echo "==> terraform fmt accepts a formatted file"
  terraform fmt -check -diff main.tf

  echo "==> terraform validate accepts a minimal configuration"
  terraform init -backend=false -input=false > /dev/null
  terraform validate

  touch $out
''
