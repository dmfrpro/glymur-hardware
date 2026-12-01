# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
{
  description = "ASUS Zenbook A16 UX3607OA hardware support";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "aarch64-linux";
      overlay =
        _final: prev:
        let
          packages = prev.lib.packagesFromDirectoryRecursive {
            inherit (prev) callPackage;
            directory = ./packages;
          };
        in
        packages
        // {
          alsa-ucm-conf = prev.callPackage ./packages/alsa-ucm-conf/package.nix {
            inherit (prev) alsa-ucm-conf fetchFromGitHub fetchpatch;
          };
          libcamera = prev.callPackage ./packages/libcamera/package.nix {
            inherit (prev) libcamera fetchpatch;
          };
          # nixpkgs gates v4l2-relayd to x86_64, but it is plain C and works on
          # aarch64. Upstreamable fix.
          v4l2-relayd = prev.v4l2-relayd.overrideAttrs (old: {
            meta = old.meta // {
              platforms = prev.lib.platforms.linux;
            };
          });
        };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ overlay ];
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "linux-firmware"
            "zenbook-ux3607oa-oem-firmware"
            "zenbook-ux3607oa-ath12k-firmware"
            "zenbook-ux3607oa-firmware"
          ];
      };
      # Dev tooling inputs (treefmt-nix) live in ./dev with their own lock
      # file, loaded through vendored flake-compat, so they stay out of the
      # public input graph. Same pattern as nixos-hardware's privateInputs.
      privateInputs =
        (import ./dev/flake-compat.nix {
          src = {
            outPath = self.outPath + "/dev";
          };
        }).defaultNix;
      treefmt = privateInputs.treefmt-nix.lib.evalModule pkgs ./dev/treefmt.nix;
    in
    {
      overlays.default = overlay;

      packages.${system} = {
        glymur-linux = pkgs.glymur-linux.kernel;
        inherit (pkgs)
          audioreach-topology
          qca-swiss-army-knife
          zenbook-ux3607oa-oem-firmware
          zenbook-ux3607oa-ath12k-firmware
          zenbook-ux3607oa-audioreach-topology
          zenbook-ux3607oa-firmware
          zenbook-ux3607oa-support
          ;
      };

      nixosModules =
        let
          zenbook-ux3607oa-module = { ... }: {
            imports = [ ./modules ];
            nixpkgs.overlays = [ overlay ];
          };
        in
        {
          zenbook-ux3607oa = zenbook-ux3607oa-module;
        };

      formatter.${system} = treefmt.config.build.wrapper;

      checks.${system} = {
        formatting = treefmt.config.build.check self;
        reuse = pkgs.runCommand "reuse-lint" { nativeBuildInputs = [ pkgs.reuse ]; } ''
          cd ${self}
          reuse lint
          touch $out
        '';
      };
    };
}
