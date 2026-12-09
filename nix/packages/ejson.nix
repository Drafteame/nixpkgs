{ pkgs }:

let
  version = "1.7.0";

  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/Shopify/ejson/releases/download/v${version}/ejson_${version}_darwin_arm64.tar.gz";
      sha256 = "157g5nkcp5ljjnr7bjynvlykxbcgvh5rh7gzkyqg8r5zd7r63f08";
    };
    "x86_64-darwin" = {
      url = "https://github.com/Shopify/ejson/releases/download/v${version}/ejson_${version}_darwin_amd64.tar.gz";
      sha256 = "00xz572x215cxag8hi1kz37d9ch2qm7fqnbvk392klfkmh2qi5h5";
    };
    "aarch64-linux" = {
      url = "https://github.com/Shopify/ejson/releases/download/v${version}/ejson_${version}_linux_arm64.tar.gz";
      sha256 = "0fc1ff5gnps1ayz43mr9lnhkb25nlcjm9n7f4m2l2fmfqy00v4n7";
    };
    "x86_64-linux" = {
      url = "https://github.com/Shopify/ejson/releases/download/v${version}/ejson_${version}_linux_amd64.tar.gz";
      sha256 = "15gnwqgncwsl8x9dgy1npi0i0sk2m1qd87l7wrdk9xg21q99kbbh";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  src = sources.${system} or (throw "Unsupported system: ${system}");
in
pkgs.stdenv.mkDerivation {
  pname = "ejson";
  inherit version;

  src = pkgs.fetchurl {
    inherit (src) url sha256;
  };

  sourceRoot = ".";

  installPhase = ''
    mkdir -p $out/bin
    cp ejson $out/bin/ejson
    chmod +x $out/bin/ejson
  '';

  meta = with pkgs.lib; {
    description = "Asymmetric keywise encryption for JSON";
    homepage = "https://github.com/Shopify/ejson";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "ejson";
  };
}
