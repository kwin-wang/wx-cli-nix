{
  description = "Standalone Nix flake for wx-cli-again (WeChat 4.x local data CLI & native MCP server)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    wx-cli-again = {
      url = "github:jackwener/wx-cli-again";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    wx-cli-again,
  }: let
    supportedSystems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];
    forAllSystems = f:
      nixpkgs.lib.genAttrs supportedSystems (system:
        f (import nixpkgs {
          inherit system;
        }));
  in {
    packages = forAllSystems (pkgs: let
      wx-cli = pkgs.rustPlatform.buildRustPackage {
        pname = "wx-cli";
        version = "0-unstable-${wx-cli-again.shortRev or "dirty"}";
        src = wx-cli-again;

        # Remove once https://github.com/jackwener/wx-cli-again/pull/29 is merged upstream
        patches = [
          ./patches/0001-linux-v2-image-key.patch
        ];

        cargoLock = {
          lockFile = "${wx-cli-again}/Cargo.lock";
        };

        nativeBuildInputs = [
          pkgs.gnumake
          pkgs.perl
          pkgs.pkg-config
        ];

        buildInputs = [
          pkgs.openssl
          pkgs.sqlcipher
          pkgs.zstd
        ];

        # Upstream enables LTO + vendored OpenSSL/SQLCipher; disable slow full LTO
        # only if you want faster CI rebuilds:
        # CARGO_PROFILE_RELEASE_LTO = "false";

        # Unit tests that touch host paths/env are not run during sandboxed build
        doCheck = false;

        meta = with pkgs.lib; {
          description = "WeChat 4.x local data CLI and native MCP server";
          homepage = "https://github.com/jackwener/wx-cli-again";
          license = licenses.asl20;
          mainProgram = "wx";
          platforms = platforms.unix;
        };
      };
    in {
      inherit wx-cli;
      default = wx-cli;
    });

    apps = forAllSystems (pkgs: {
      default = {
        type = "app";
        program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.wx-cli}/bin/wx";
      };
    });

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
