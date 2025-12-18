{
  description = "Personal reusable dev shells (Chisel3 3.5.1 / chiseltest 0.5.1 / Verilator 4.228)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        verilator_4_228 = pkgs.verilator.overrideAttrs (old: rec {
          version = "4.228";
          src = pkgs.fetchFromGitHub {
            owner = "verilator";
            repo = "verilator";
            rev = "v${version}";
            sha256 = "sha256-ToYad8cvBF3Mio5fuT4Ce4zXbWxFxd6smqB1TxvlHao=";
          };

          doCheck = false;

          nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
            pkgs.autoconf
            pkgs.automake
            pkgs.flex
            pkgs.bison
            pkgs.perl
            pkgs.python3
            pkgs.gnumake
            pkgs.pkg-config
          ];
        });

        sbtWrapped = pkgs.writeShellApplication {
          name = "sbt";
          runtimeInputs = [ pkgs.sbt ];
          text = builtins.readFile ./scripts/sbt-wrapper.sh;
        };

      in
      {
        devShells.chisel351 = pkgs.mkShell {
          name = "chisel3-3.5.1-shell";

          packages = [
            pkgs.temurin-bin-17

            # build tools
            sbtWrapped
            pkgs.scala_2_13

            # native toolchain for verilator backend
            verilator_4_228
            pkgs.clang
            pkgs.gcc
            pkgs.gnumake
            pkgs.cmake
            pkgs.pkg-config

            # typical helpers
            pkgs.git
            pkgs.which
            pkgs.jq
            pkgs.python3
          ];

          shellHook = ''
            export JAVA_HOME=${pkgs.temurin-bin-17}
            export PATH="$JAVA_HOME/bin:$PATH"

            echo "[nix] Java: $(java -version 2>&1 | head -n 1)"
            echo "[nix] sbt : $(which sbt)"
          '';
        };
      }
    );
}
