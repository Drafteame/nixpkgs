{ pkgs }:

let
  version = "0.33.1";

  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/apple/pkl/releases/download/${version}/pkl-macos-aarch64";
      sha256 = "1dqnpahghllgmbmzy1l97a7fxpy6208f3gbf9fyp2msaabvdv4vg";
    };
    # x86_64-darwin is intentionally omitted: upstream stopped shipping the
    # macos-amd64 binary in 0.33.0 (https://github.com/apple/pkl).
    "aarch64-linux" = {
      url = "https://github.com/apple/pkl/releases/download/${version}/pkl-linux-aarch64";
      sha256 = "1y9nak6v5vdh4kabiq3cwghrbprkk0hz397hw4r78gdivab20xaa";
    };
    "x86_64-linux" = {
      url = "https://github.com/apple/pkl/releases/download/${version}/pkl-linux-amd64";
      sha256 = "0i3wq5nxqckbnmrfgx2alzsysxsznagkrl4mw84rs4ri9yxskg5c";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  src = sources.${system} or (throw "Unsupported system: ${system}");
in
pkgs.stdenv.mkDerivation {
  pname = "pkl";
  inherit version;

  src = pkgs.fetchurl {
    inherit (src) url sha256;
  };

  dontUnpack = true;

  nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [
    pkgs.autoPatchelfHook
  ];

  buildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [
    pkgs.stdenv.cc.cc.lib
    pkgs.zlib
  ];

  installPhase = ''
    mkdir -p $out/bin
    cp $src $out/bin/pkl
    chmod +x $out/bin/pkl
  '';

  meta = with pkgs.lib; {
    description = "A configuration as code language with rich validation and tooling";
    homepage = "https://pkl-lang.org";
    license = licenses.asl20;
    platforms = builtins.attrNames sources;
    mainProgram = "pkl";
  };
}
