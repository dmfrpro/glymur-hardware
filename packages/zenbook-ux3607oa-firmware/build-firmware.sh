#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

# Builds the ASUS Zenbook A16 UX3607OA firmware package:
#   - DSP/NPU/GFX firmware extracted from the ASUS Qualcomm BSP
#   - QCC2072 WiFi board-2.bin with the ASUS calibration entry added
#   - QCC2072 Bluetooth rampatch and NVM payloads
#   - AudioReach topology built from the pinned upstream A16 m4 source
set -euo pipefail

if (( $# != 5 )); then
    printf 'Usage: %s <SOC-package.exe> <stock-firmware-dir> <ath12k-bdencoder> <output-dir> <audioreach-src>\n' "$0" >&2
    exit 2
fi

bsp=$1
stock=$2
encoder=$3
out=$4
audioreach=$5

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$out"

# --- Extract the ASUS Qualcomm BSP ---

7zz x -y "$bsp" -o"$work/bsp" \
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

# --- DSP/NPU/GFX firmware ---

fw="$out/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA"
install -d "$fw"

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

for rel in "${files[@]}"; do
    install -m 0644 "$work/bsp/QualcommBSP/$rel" "$fw/$(basename "$rel")"
done

bluetooth="$out/lib/firmware/qca"
install -d "$bluetooth"
install -m 0644 "$work/bsp/QualcommBSP/WIFI_BT/qcbluetooth8480/"clnbt* "$bluetooth/"

# --- WiFi board database ---

calibration="$work/bsp/QualcommBSP/WIFI_BT/qcwlancol8480/bdwlan_qcc2072_1p0_ncm820A.elf"
variant='bus=pci,vendor=17cb,device=1112,subsystem-vendor=105b,subsystem-device=e14f,qmi-chip-id=33,qmi-board-id=255,variant=UX3407Q'

if [[ -f "$stock/ath12k/QCC2072/hw1.0/board-2.bin" ]]; then
    cp "$stock/ath12k/QCC2072/hw1.0/board-2.bin" "$work/board-2.bin"
elif [[ -f "$stock/ath12k/QCC2072/hw1.0/board-2.bin.zst" ]]; then
    zstd -dc "$stock/ath12k/QCC2072/hw1.0/board-2.bin.zst" > "$work/board-2.bin"
else
    printf 'No QCC2072 board-2.bin found under %s\n' "$stock" >&2
    exit 1
fi

chmod u+w "$work/board-2.bin"
[[ -f "$calibration" ]] || { printf 'Missing calibration payload: %s\n' "$calibration" >&2; exit 1; }

python3 "$encoder" --add-board \
    "$work/board-2.bin" \
    "$calibration" \
    "$variant" | tee "$work/add-board.log"

python3 "$encoder" --info "$work/board-2.bin" | tee "$work/board-info.log"

wifi="$out/lib/firmware/ath12k/QCC2072/hw1.0"
install -d "$wifi" "$out/share/zenbook-ux3607oa"
zstd -19 -q -f "$work/board-2.bin" -o "$wifi/board-2.bin.zst"
zstd -t -q "$wifi/board-2.bin.zst"
install -m 0644 "$work/add-board.log" "$work/board-info.log" "$out/share/zenbook-ux3607oa/"

# --- AudioReach topology ---

topology="$work/topology"
m4_source=glymur/GLYMUR-ASUS-Zenbook-A16-UX3607OA.m4
install -d "$topology" "$out/lib/firmware/qcom/glymur/ASUSTeK"
(
    cd "$audioreach"
    m4 -I . "$m4_source" > "$topology/GLYMUR-A16.conf"
    sha256sum "$m4_source" > "$topology/source.sha256"
)
alsatplg -c "$topology/GLYMUR-A16.conf" -o "$topology/GLYMUR-A16.tplg"

install -m 0644 "$topology/GLYMUR-A16.tplg" \
    "$out/lib/firmware/qcom/glymur/GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin"
ln -sfn ../GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin \
    "$out/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA-tplg.bin"
install -Dm0644 "$audioreach/LICENSE.BSD-3-Clause" \
    "$out/share/doc/zenbook-ux3607oa-firmware/LICENSE.audioreach-topology"
{
    printf 'audioreach_commit=592149f12d1606ba905f4a70dfa4d436c3aac160\n'
    alsatplg --version
    cat "$topology/source.sha256"
    sha256sum "$topology/GLYMUR-A16.tplg"
} > "$out/share/zenbook-ux3607oa/GLYMUR-A16.build.txt"
