{ pkgs }:

# terraform pinned to the official release from releases.hashicorp.com.
#
# nixpkgs ships terraform under the BSL license, which Hydra does not build, so
# cache.nixos.org has no binary for it and every machine compiles it from
# source. The release zip holds the binary HashiCorp distributes for the four
# supported systems.
#
# To refresh, take the sha256 of each zip from the release's SHA256SUMS
# (https://releases.hashicorp.com/terraform/<version>/terraform_<version>_SHA256SUMS)
# and convert it:
#   nix hash convert --hash-algo sha256 --to sri <hex>
# and bump expectedVersion in nix/checks/terraform.nix.
let
  version = "1.17.3";

  sources = {
    "aarch64-darwin" = {
      suffix = "darwin_arm64";
      hash = "sha256-HsgYaU9JBaAW802vEx6m6KBY0cj7Ax7KO2OhnR8i0YQ=";
    };
    "x86_64-darwin" = {
      suffix = "darwin_amd64";
      hash = "sha256-9dxBX/k2iwhW88l8kBkb9HFfn5z8vW6cmSZRXNH58sQ=";
    };
    "aarch64-linux" = {
      suffix = "linux_arm64";
      hash = "sha256-93bHm/2KucLd7zaiosJ7i0T5zQq1b35s4eOeWISphds=";
    };
    "x86_64-linux" = {
      suffix = "linux_amd64";
      hash = "sha256-wCDaPiuearFIQRkDS/5CM6orFmn8EOJFXt3tAgzNBRA=";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  source = sources.${system} or (throw "Unsupported system: ${system}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "terraform";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://releases.hashicorp.com/terraform/${version}/terraform_${version}_${source.suffix}.zip";
    inherit (source) hash;
  };

  nativeBuildInputs = [ pkgs.unzip ];

  # The zip is flat: LICENSE.txt and the terraform binary.
  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 terraform $out/bin/terraform

    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Terraform CLI (official prebuilt release)";
    homepage = "https://www.terraform.io";
    license = licenses.bsl11;
    platforms = builtins.attrNames sources;
    mainProgram = "terraform";
  };
}
