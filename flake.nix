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
            inherit (prev) alsa-ucm-conf fetchFromGitHub;
          };
          audioreach-topology = prev.audioreach-topology.overrideAttrs (_: {
            version = "1.0.6-unstable-2026-11-27";
            src = prev.fetchFromGitHub {
              owner = "linux-msm";
              repo = "audioreach-topology";
              rev = "592149f12d1606ba905f4a70dfa4d436c3aac160";
              hash = "sha256-f/rrJoKN2KwghDSxEyI1IkZjsrXikGi0nv7EXepYa8o=";
            };
          });
          libcamera = prev.callPackage ./packages/libcamera/package.nix {
            inherit (prev) libcamera fetchpatch;
          };
        };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ overlay ];
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "linux-firmware"
            "zenbook-ux3607oa-oem-firmware"
            "zenbook-ux3607oa-hexagon-dsp"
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
        qcom-va-driver-with-hardware-tests = pkgs.callPackage ./packages/qcom-va-driver/package.nix {
          withHardwareTests = true;
        };
        inherit (pkgs)
          audioreach-topology
          debugcc
          fastrpc
          libqcnpuperf
          mink-idl-compiler
          minkipc
          qaic
          qca-swiss-army-knife
          qcom-va-driver
          quic-teec
          zenbook-ux3607oa-hexagon-dsp
          zenbook-ux3607oa-soc-package
          zenbook-ux3607oa-oem-firmware
          zenbook-ux3607oa-audioreach-topology
          zenbook-ux3607oa-firmware
          zenbook-ux3607oa-sleep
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
