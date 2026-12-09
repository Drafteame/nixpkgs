{ pkgs }:

let
  inherit (pkgs) lib;
  version = "3.14.10";
  release = "20261201";

  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/astral-sh/python-build-standalone/releases/download/${release}/cpython-${version}+${release}-aarch64-apple-darwin-install_only.tar.gz";
      sha256 = "0dq9jn51li2yskrc73gzj0ya7rk89vsx4vxcq4k4p428pvdvvr5d";
    };
    "x86_64-darwin" = {
      url = "https://github.com/astral-sh/python-build-standalone/releases/download/${release}/cpython-${version}+${release}-x86_64-apple-darwin-install_only.tar.gz";
      sha256 = "00xg8d2pvnf4n17gmih9axhvrk5bz4vzb6dj91xw8pr2ganjcid6";
    };
    "aarch64-linux" = {
      url = "https://github.com/astral-sh/python-build-standalone/releases/download/${release}/cpython-${version}+${release}-aarch64-unknown-linux-gnu-install_only.tar.gz";
      sha256 = "1v781lc6hqpfkx8sj43pirzimz20k45g5gx8wb1dmvnll7zs44zl";
    };
    "x86_64-linux" = {
      url = "https://github.com/astral-sh/python-build-standalone/releases/download/${release}/cpython-${version}+${release}-x86_64-unknown-linux-gnu-install_only.tar.gz";
      sha256 = "0g7qk8r6br2nrd9vy0avbs42802s8vplshjwy5sjr4l3ckilv9xb";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  src = sources.${system} or (throw "python.nix: unsupported system ${system}");
in
pkgs.stdenv.mkDerivation {
  pname = "python";
  inherit version;

  src = pkgs.fetchurl {
    inherit (src) url sha256;
  };

  sourceRoot = "python";

  nativeBuildInputs = lib.optionals pkgs.stdenv.isLinux [
    pkgs.autoPatchelfHook
  ];

  buildInputs = lib.optionals pkgs.stdenv.isLinux [
    pkgs.stdenv.cc.cc.lib
    pkgs.zlib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R . $out/

    runHook postInstall
  '';

  meta = with lib; {
    description = "Standalone, relocatable CPython distribution (python-build-standalone)";
    homepage = "https://github.com/astral-sh/python-build-standalone";
    license = licenses.psfl;
    platforms = builtins.attrNames sources;
    mainProgram = "python3";
  };
}
