{ pkgs }:

# draft-deploy (Drafteame's deploy engine CLI) pinned to the official prebuilt release.
#
# The upstream flake builds draft-deploy from source, so every machine compiles
# it. The release ships the same binary built by goreleaser for the four
# supported systems.
#
# To refresh, take the sha256 of each tarball from the release's checksums.txt
# (https://github.com/Drafteame/draft-deploy/releases) and convert it:
#   nix hash convert --hash-algo sha256 --to sri <hex>
# and bump expectedVersion in nix/checks/draft-deploy.nix.
let
  version = "0.22.3";

  sources = {
    "aarch64-darwin" = {
      suffix = "darwin_arm64";
      hash = "sha256-BBmtmLOFkEudAguW21kUXxdzgTHWdCdHmemaniAYrVA=";
    };
    "x86_64-darwin" = {
      suffix = "darwin_amd64";
      hash = "sha256-c1A/4jfoKVB+tNHd7/6gBSE9lsxrEOPdTzN0ZdyIWvA=";
    };
    "aarch64-linux" = {
      suffix = "linux_arm64";
      hash = "sha256-nGOH/oCH5ANU3DbaSOLxbWpLixnWxgqbQliBAAIJhMk=";
    };
    "x86_64-linux" = {
      suffix = "linux_amd64";
      hash = "sha256-o5dIi8hlnCI9hvRcfhuC6t8nUMHrHvNgcPqtFKIg1X4=";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  source = sources.${system} or (throw "Unsupported system: ${system}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "draft-deploy";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/Drafteame/draft-deploy/releases/download/v${version}/draft-deploy_${source.suffix}_${version}.tar.gz";
    inherit (source) hash;
  };

  # The tarball is flat: CHANGELOG.md and the binary.
  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 draft-deploy $out/bin/draft-deploy

    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Drafteame deploy engine CLI (official prebuilt release)";
    homepage = "https://github.com/Drafteame/draft-deploy";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "draft-deploy";
  };
}
