# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.resumeDevice = lib.mkIf (
    builtins.length config.swapDevices == 1
  ) (builtins.head config.swapDevices).device;

  boot.kernelParams = [
    "mem_sleep_default=s2idle"
    "asus_glymur_ec.fan_profile=2"
  ];

  services.logind.settings.Login.SleepOperation = "suspend";

  environment.etc."systemd/system-sleep/zenbook-ux3607oa-sleep" = {
    source = "${pkgs.zenbook-ux3607oa-support}/bin/zenbook-ux3607oa-sleep";
    mode = "0755";
  };
  services.udev.packages = [ pkgs.zenbook-ux3607oa-support ];
}
