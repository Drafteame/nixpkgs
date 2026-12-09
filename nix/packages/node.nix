{ pkgs }:

let
  inherit (pkgs) lib;
  version = "24.23.0";

  # sha256 hashes come from https://nodejs.org/dist/v${version}/SHASUMS256.txt
  # (hex is accepted by fetchurl as-is).
  platforms = {
    "aarch64-darwin" = {
      suffix = "darwin-arm64";
      sha256 = "fceeebf57c1f4f18aa6aa92114e60e3a55fa8a31210fffac52a2886b24a957c6";
    };
    "x86_64-darwin" = {
      suffix = "darwin-x64";
      sha256 = "fea7684ed898b204119a840a8283e7062eb61c5a185c1965996d2ebfc36ef666";
    };
    "aarch64-linux" = {
      suffix = "linux-arm64";
      sha256 = "bf65da170e4379961830989f2ae8e56cc537797ff836568da955ea66a267a7fd";
    };
    "x86_64-linux" = {
      suffix = "linux-x64";
      sha256 = "87245483164e626bcc267117435d5642609c53df37a26cc51d9545cc9956b49a";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  platform = platforms.${system}
    or (throw "node.nix: unsupported system ${system}");
in
pkgs.stdenv.mkDerivation {
  pname = "node";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://nodejs.org/dist/v${version}/node-v${version}-${platform.suffix}.tar.gz";
    inherit (platform) sha256;
  };

  nativeBuildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.autoPatchelfHook
  ];

  buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchShebangs = true;

  # npm, npx and corepack are dropped on purpose: the `npm` and `pnpm`
  # packages provide the package managers so they stay optional.
  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R . $out/
    rm -rf $out/bin/npm $out/bin/npx $out/bin/corepack \
           $out/lib/node_modules/npm $out/lib/node_modules/corepack
    rmdir $out/lib/node_modules $out/lib 2>/dev/null || true

    runHook postInstall
  '';

  meta = with lib; {
    description = "Node.js JavaScript runtime (pinned official binary release, without npm)";
    homepage = "https://nodejs.org";
    license = licenses.mit;
    platforms = builtins.attrNames platforms;
    mainProgram = "node";
  };
}
