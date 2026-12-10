{ pkgs, node }:

let
  inherit (pkgs) lib;
  version = "12.26.0";

  # sha256 hashes come from the GitHub release asset digests:
  #   gh api repos/pnpm/pnpm/releases/tags/v${version} --jq '.assets[] | .name + " " + .digest'
  # (hex is accepted by fetchurl as-is).
  platforms = {
    "aarch64-darwin" = {
      suffix = "darwin-arm64";
      sha256 = "3b71a8a0cf3f1bdb8d65c2d06bf54575201ee4a62b7ec568e874af5c31022760";
    };
    "x86_64-darwin" = {
      suffix = "darwin-x64";
      sha256 = "8d224eb669a321628a167a4dc0dcacbf25d3aea446b67683f8340aa7858e8805";
    };
    "aarch64-linux" = {
      suffix = "linux-arm64";
      sha256 = "321767eb7939c3d09577fed77d1c0c1b0802b690000f301382ea0b9297e01c2e";
    };
    "x86_64-linux" = {
      suffix = "linux-x64";
      sha256 = "1b27412c9d86763b5722a6e563c34f894e9ddcfa8f613d8778a476633b4e4402";
    };
  };

  inherit (pkgs.stdenv.hostPlatform) system;
  platform = platforms.${system}
    or (throw "pnpm.nix: unsupported system ${system}");

  # Setup hooks run while the environment is built (HOME=/homeless-shelter) and
  # `nix develop` restores the real HOME afterwards, so the PATH update is also
  # appended to shellHook, which runs once the user's shell has started.
  pnpmGlobalPathHook = pkgs.writeText "pnpm-global-path-hook.sh" ''
    _draftea_pnpm_global_path() {
      if [ -n "''${HOME:-}" ] && [ "$HOME" != /homeless-shelter ]; then
        local bin="''${PNPM_HOME:-$HOME/.pnpm-global}/bin"
        case ":$PATH:" in
          *":$bin:"*) ;;
          *) export PATH="$PATH:$bin" ;;
        esac
      fi
    }
    _draftea_pnpm_global_path
    shellHook="''${shellHook:-}"$'\n_draftea_pnpm_global_path\n'
  '';
in
pkgs.stdenv.mkDerivation {
  pname = "pnpm";
  inherit version;

  # The standalone release is a native executable plus a dist/ directory; the
  # registry package is only a placeholder that fetches the binary on install.
  src = pkgs.fetchurl {
    url = "https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-${platform.suffix}.tar.gz";
    inherit (platform) sha256;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ pkgs.makeWrapper ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.autoPatchelfHook ];

  buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchShebangs = true;

  # pnpm has no builtin config file, so the wrapper defaults PNPM_HOME to
  # $HOME/.pnpm-global (only when unset), creates it and puts its bin/ on
  # PATH because `pnpm add -g` refuses to run when the global bin dir
  # ($PNPM_HOME/bin) is missing from PATH. node stays on PATH so lifecycle
  # scripts and node-gyp work.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/pnpm $out/bin
    cp -R pnpm dist $out/lib/pnpm/

    makeWrapper $out/lib/pnpm/pnpm $out/bin/pnpm \
      --suffix PATH : ${node}/bin \
      --run 'if [ -z "''${PNPM_HOME:-}" ] && [ -n "''${HOME:-}" ]; then export PNPM_HOME="$HOME/.pnpm-global"; fi' \
      --run 'if [ -n "''${PNPM_HOME:-}" ]; then mkdir -p "$PNPM_HOME/bin" 2>/dev/null || true; case ":$PATH:" in *":$PNPM_HOME/bin:"*) ;; *) export PATH="$PATH:$PNPM_HOME/bin";; esac; fi'

    mkdir -p $out/nix-support
    cp ${pnpmGlobalPathHook} $out/nix-support/setup-hook

    runHook postInstall
  '';

  meta = with lib; {
    description = "Fast, disk space efficient package manager, global installs under $HOME/.pnpm-global";
    homepage = "https://pnpm.io";
    license = licenses.mit;
    inherit (node.meta) platforms;
    mainProgram = "pnpm";
  };
}
