# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  fetchurl,
  _7zz,
}:

let
  socPackage = fetchurl {
    url = "https://dlcdnets.asus.com/pub/ASUS/nb/Image/Driver/DriverPackage/50616/SOCPackage_forWebSite_Qualcomm_Z_V1.312.4500.0_50616.exe";
    hash = "sha256-6PI4msXU39MKGoSB7DweKC8kuuoomEFDUdC26x+ooLM=";
  };
in
runCommand "zenbook-ux3607oa-oem-firmware-1.312.4500.0"
  {
    nativeBuildInputs = [ _7zz ];

    meta = {
      description = "ASUS Zenbook A16 UX3607OA OEM firmware payloads";
      license = lib.licenses.unfreeRedistributableFirmware;
      platforms = [ "aarch64-linux" ];
    };
  }
  ''
    7zz x -y ${socPackage} -o./bsp \
      'QualcommBSP/WIFI_BT/qcwlancol8480/bdwlan_qcc2072_1p0_ncm820A.elf' \
      'QualcommBSP/WIFI_BT/qcbluetooth8480/clnbtfw10.tlv' \
      'QualcommBSP/WIFI_BT/qcbluetooth8480/clnbtnv10.*' \
      'QualcommBSP/GFX/qcdx8480/qcdxkmsuc8480.mbn' \
      'QualcommBSP/GFX/qcdx8480/qcvss8480.mbn' \
      'QualcommBSP/Subsystem/qcsubsys_ext_soccp8480/soccpr.jsn' \
      'QualcommBSP/NPU/qcnspmcdm8480/cdsp_dtbs.elf' \
      'QualcommBSP/NPU/qcnspmcdm8480/qccdsp8480.mbn' \
      'QualcommBSP/Subsystem/qcsubsys_ext_adsp8480/adspua.jsn' \
      'QualcommBSP/Subsystem/qcsubsys_ext_adsp8480/adsps.jsn' \
      'QualcommBSP/Subsystem/qcsubsys_ext_adsp8480/adspr.jsn' \
      'QualcommBSP/Subsystem/qcsubsys_ext_adsp8480/adsp_dtbs.elf' \
      'QualcommBSP/Subsystem/qcsubsys_ext_adsp8480/qcadsp8480.mbn'

    firmware="$out/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA"
    install -d "$firmware"

    files=(
      Subsystem/qcsubsys_ext_adsp8480/qcadsp8480.mbn
      Subsystem/qcsubsys_ext_adsp8480/adsp_dtbs.elf
      Subsystem/qcsubsys_ext_adsp8480/adspr.jsn
      Subsystem/qcsubsys_ext_adsp8480/adsps.jsn
      Subsystem/qcsubsys_ext_adsp8480/adspua.jsn
      NPU/qcnspmcdm8480/qccdsp8480.mbn
      NPU/qcnspmcdm8480/cdsp_dtbs.elf
      Subsystem/qcsubsys_ext_soccp8480/soccpr.jsn
      GFX/qcdx8480/qcdxkmsuc8480.mbn
      GFX/qcdx8480/qcvss8480.mbn
    )

    for file in "''${files[@]}"; do
      install -m 0644 "./bsp/QualcommBSP/$file" "$firmware/$(basename "$file")"
    done

    install -Dm0644 ./bsp/QualcommBSP/WIFI_BT/qcbluetooth8480/clnbt* \
      -t "$out/lib/firmware/qca"
    install -Dm0644 \
      ./bsp/QualcommBSP/WIFI_BT/qcwlancol8480/bdwlan_qcc2072_1p0_ncm820A.elf \
      "$out/share/zenbook-ux3607oa-oem-firmware/bdwlan_qcc2072_1p0_ncm820A.elf"
  ''
