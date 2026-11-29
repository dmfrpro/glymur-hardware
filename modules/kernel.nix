# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.kernelPackages = pkgs.glymur-linux;
  boot.kernelParams = [ "cma=128M" ];
  boot.kernelModules = [ "ps883x" ];

  system.systemBuilderCommands =
    let
      finalKernel = config.boot.kernelPackages.rebuildImage {
        inherit (config.system) modulesTree;
      };
      kernelPath = "${finalKernel}/${config.boot.kernelPackages.kernel.target}";
    in
    lib.mkAfter ''
      ln -sf -- ${lib.escapeShellArg kernelPath} $out/kernel
    '';
}
