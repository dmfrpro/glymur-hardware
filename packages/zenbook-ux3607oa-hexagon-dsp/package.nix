# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  zenbook-ux3607oa-soc-package,
  _7zz,
}:

runCommand "zenbook-ux3607oa-hexagon-dsp-00304"
  {
    nativeBuildInputs = [ _7zz ];

    passthru.firmwareVersion = "CDSP.HT.3.3-00304-GLYMUR-1";

    meta = {
      description = "Firmware-matched ASUS UX3607OA CDSP FastRPC shells and C++ runtime";
      license = lib.licenses.unfreeRedistributableFirmware;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "aarch64-linux" ];
    };
  }
  ''
    7zz x -y ${zenbook-ux3607oa-soc-package} \
      'QualcommBSP/NPU/qcnspmcdm8480/CDSP/*' \
      'QualcommBSP/NPU/qcnspmcdm8480/qccdsp8480.mbn' > /dev/null
    cd QualcommBSP/NPU/qcnspmcdm8480

    install -Dm0644 \
      CDSP/fastrpc_shell_3 \
      CDSP/fastrpc_shell_unsigned_3 \
      CDSP/libc++.so.1 \
      CDSP/libc++abi.so.1 \
      CDSP/libsysmonquery_skel.so \
      -t "$out/lib/dsp/cdsp"
  ''
