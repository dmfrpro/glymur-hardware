# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ lib, ... }:
{
  nixpkgs.hostPlatform = "aarch64-linux";

  hardware.bluetooth.enable = true;

  hardware.deviceTree = {
    enable = true;
    name = "qcom/glymur-asus-zenbook-a16-ux3607oa.dtb";
  };

  boot.supportedFilesystems.zfs = lib.mkDefault false;

  # The Glymur fTPM lives behind QSEECOM/TEE and is not usable yet.
  systemd.tpm2.enable = false;
  boot.initrd.systemd.tpm2.enable = false;
}
