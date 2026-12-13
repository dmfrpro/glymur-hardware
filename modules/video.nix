# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.hardware.asus-zenbook-a16.videoAcceleration;
in
{
  options.hardware.asus-zenbook-a16.videoAcceleration = {
    enable = lib.mkEnableOption "experimental Qualcomm Iris VA-API acceleration";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.qcom-va-driver;
      defaultText = lib.literalExpression "pkgs.qcom-va-driver";
      description = "VA-API driver package for the Qualcomm Iris decoder and encoder.";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = lib.mkDefault true;
      extraPackages = [ cfg.package ];
    };

    environment.sessionVariables.GST_VA_ALL_DRIVERS = lib.mkDefault "1";

    services.fastrpc = {
      enable = true;
      package = lib.mkDefault cfg.package.fastrpc;
      dspPackages = [
        cfg.package
        pkgs.zenbook-ux3607oa-hexagon-dsp
      ];
      machineName = "ASUS Zenbook A16 (UX3607OA)";
      domains = [ "cdsp" ];
    };
  };
}
