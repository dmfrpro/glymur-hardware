# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  fetchFromGitHub,
  fetchurl,
  _7zz,
  alsa-utils,
  gnum4,
  python3,
  zstd,
  linux-firmware,
}:

let
  socPackage = fetchurl {
    url = "https://dlcdnets.asus.com/pub/ASUS/nb/Image/Driver/DriverPackage/50616/SOCPackage_forWebSite_Qualcomm_Z_V1.312.4500.0_50616.exe";
    hash = "sha256-6PI4msXU39MKGoSB7DweKC8kuuoomEFDUdC26x+ooLM=";
  };

  # qca-swiss-army-knife encoder for the QCC2072 board database.
  ath12kBdencoder = fetchFromGitHub {
    owner = "qualcomm";
    repo = "qca-swiss-army-knife";
    rev = "52c32927aeef054b9aec78501c2386868c2956a3";
    hash = "sha256-07oFyiUgwxihB3G5E9Ixx/tNNne1CHUlZgoJ/obEYUs=";
  };

  audioreachTopology = fetchFromGitHub {
    owner = "linux-msm";
    repo = "audioreach-topology";
    rev = "592149f12d1606ba905f4a70dfa4d436c3aac160";
    hash = "sha256-f/rrJoKN2KwghDSxEyI1IkZjsrXikGi0nv7EXepYa8o=";
  };

in
runCommand "zenbook-ux3607oa-firmware-1.312.4500.0"
  {
    nativeBuildInputs = [
      _7zz
      alsa-utils
      gnum4
      python3
      zstd
    ];

    compressFirmware = false;

    meta = {
      description = "ASUS Zenbook A16 UX3607OA DSP, Bluetooth, QCC2072, and AudioReach firmware";
      license = lib.licenses.unfreeRedistributableFirmware;
      platforms = [ "aarch64-linux" ];
      priority = 0;
    };
  }
  ''
    bash ${./build-firmware.sh} \
      ${socPackage} \
      ${linux-firmware}/lib/firmware \
      ${ath12kBdencoder}/tools/scripts/ath12k/ath12k-bdencoder \
      $out \
      ${audioreachTopology}
  ''
