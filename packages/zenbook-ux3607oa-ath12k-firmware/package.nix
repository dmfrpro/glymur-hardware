# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  zstd,
  linux-firmware,
  qca-swiss-army-knife,
  zenbook-ux3607oa-oem-firmware,
}:

runCommand "zenbook-ux3607oa-ath12k-firmware-1.312.4500.0"
  {
    nativeBuildInputs = [
      qca-swiss-army-knife
      zstd
    ];

    meta = {
      description = "ASUS Zenbook A16 UX3607OA QCC2072 board database";
      license = lib.licenses.unfreeRedistributableFirmware;
      platforms = [ "aarch64-linux" ];
    };
  }
  ''
    stock=${linux-firmware}/lib/firmware
    calibration=${zenbook-ux3607oa-oem-firmware}/share/zenbook-ux3607oa-oem-firmware/bdwlan_qcc2072_1p0_ncm820A.elf
    variant='bus=pci,vendor=17cb,device=1112,subsystem-vendor=105b,subsystem-device=e14f,qmi-chip-id=33,qmi-board-id=255,variant=UX3407Q'

    if [[ -f "$stock/ath12k/QCC2072/hw1.0/board-2.bin" ]]; then
      cp "$stock/ath12k/QCC2072/hw1.0/board-2.bin" ./board-2.bin
    elif [[ -f "$stock/ath12k/QCC2072/hw1.0/board-2.bin.zst" ]]; then
      zstd -dc "$stock/ath12k/QCC2072/hw1.0/board-2.bin.zst" > ./board-2.bin
    else
      printf 'No QCC2072 board-2.bin found under %s\n' "$stock" >&2
      exit 1
    fi

    chmod u+w ./board-2.bin
    ath12k-bdencoder --add-board \
      ./board-2.bin \
      "$calibration" \
      "$variant" | tee ./add-board.log
    ath12k-bdencoder --info ./board-2.bin | tee ./board-info.log

    install -Dm0644 ./board-2.bin "$out/lib/firmware/ath12k/QCC2072/hw1.0/board-2.bin"
    install -Dm0644 ./add-board.log ./board-info.log -t "$out/share/zenbook-ux3607oa"
  ''
