# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ lib, pkgs, ... }:
{
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = lib.mkBefore [ pkgs.zenbook-ux3607oa-firmware ];

  boot.initrd.extraFirmwarePaths = [
    "ath12k/QCC2072/hw1.0/Notice.txt.zst"
    "ath12k/QCC2072/hw1.0/board-2.bin.zst"
    "ath12k/QCC2072/hw1.0/firmware-2.bin.zst"
    "qcom/glymur/GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin"
    "qcom/glymur/ASUSTeK/UX3607OA-tplg.bin"
    "qcom/glymur/ASUSTeK/UX3607OA/qcadsp8480.mbn"
    "qcom/glymur/ASUSTeK/UX3607OA/adsp_dtbs.elf"
    "qcom/glymur/ASUSTeK/UX3607OA/adspr.jsn"
    "qcom/glymur/ASUSTeK/UX3607OA/adspua.jsn"
  ];
}
