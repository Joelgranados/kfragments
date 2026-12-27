# SPDX-License-Identifier: copyleft-next-0.3.1
{
  description = "kfragments: Linux kernel configuration fragments";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        kfragments = pkgs.stdenv.mkDerivation {
          pname = "kfragments";
          version = "0";
          src = ./.;
          # stdenv would rewrite #!/bin/sh to its own bash; the installed
          # script stays the tree's, byte for byte.
          dontPatchShebangs = true;
          installPhase = ''
            mkdir --parents $out/bin $out/share/kfragments $out/nix-support
            cp --recursive kernel defconfigs scripts $out/share/kfragments
            ln --symbolic ../share/kfragments/scripts/verify_config.sh $out/bin/verify_config.sh
            echo "export KFRAGMENTS_PATH=$out/share/kfragments" > $out/nix-support/setup-hook
          '';
        };
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.kfragments;
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
