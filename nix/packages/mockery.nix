{ pkgs }:

let
  version = "3.9.2";

  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/vektra/mockery/releases/download/v${version}/mockery_${version}_Darwin_arm64.tar.gz";
      sha256 = "02xcpm34hipbwimb7pzg3kjnhjayl2b0k5zmmjl0fylinphaz4cq";
    };
    "x86_64-darwin" = {
      url = "https://github.com/vektra/mockery/releases/download/v${version}/mockery_${version}_Darwin_x86_64.tar.gz";
      sha256 = "1b5lsqpgcamvzcdvp4yfzn183c3hkad2v426li2yxgg5bwpiqf5s";
    };
    "aarch64-linux" = {
      url = "https://github.com/vektra/mockery/releases/download/v${version}/mockery_${version}_Linux_arm64.tar.gz";
      sha256 = "07zdiwpacr2lm7s48hpw0zsr5aizhjnkx2i94g2g3pls1idxr4hz";
    };
    "x86_64-linux" = {
      url = "https://github.com/vektra/mockery/releases/download/v${version}/mockery_${version}_Linux_x86_64.tar.gz";
      sha256 = "1v45hzk7inai153fmf5mcb8cwg3vk26sjq0c7xld3vbirkakkcyd";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  src = sources.${system} or (throw "Unsupported system: ${system}");
in
pkgs.stdenv.mkDerivation {
  pname = "mockery";
  inherit version;

  src = pkgs.fetchurl {
    inherit (src) url sha256;
  };

  sourceRoot = ".";

  installPhase = ''
    mkdir -p $out/bin
    cp mockery $out/bin/mockery
    chmod +x $out/bin/mockery
  '';

  meta = with pkgs.lib; {
    description = "Mock code autogenerator for Go interfaces";
    homepage = "https://github.com/vektra/mockery";
    license = licenses.bsd3;
    platforms = builtins.attrNames sources;
    mainProgram = "mockery";
  };
}
