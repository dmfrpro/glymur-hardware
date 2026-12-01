# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  linux-firmware,
  zenbook-ux3607oa-oem-firmware,
  zenbook-ux3607oa-ath12k-firmware,
  zenbook-ux3607oa-audioreach-topology,
}:

runCommand "zenbook-ux3607oa-firmware-1.312.4500.0"
  {
    meta = {
      description = "Linux firmware with ASUS Zenbook A16 UX3607OA support";
      license = lib.licenses.unfreeRedistributableFirmware;
      platforms = [ "aarch64-linux" ];
      priority = 0;
    };
  }
  ''
    mkdir -p "$out"
    cp -a --reflink=auto ${linux-firmware}/. "$out/"

    for package in ${
      lib.escapeShellArgs [
        zenbook-ux3607oa-oem-firmware
        zenbook-ux3607oa-ath12k-firmware
        zenbook-ux3607oa-audioreach-topology
      ]
    }; do
      find "$out" -type d -exec chmod u+w {} +
      cp -a --remove-destination "$package/." "$out/"
    done
  ''
