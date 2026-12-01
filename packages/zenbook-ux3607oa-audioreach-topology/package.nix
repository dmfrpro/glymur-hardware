# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  runCommand,
  alsa-utils,
  audioreach-topology,
}:

let
  topologyFile = "${audioreach-topology}/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA/GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin";
in
runCommand "zenbook-ux3607oa-audioreach-topology-${audioreach-topology.version}"
  {
    nativeBuildInputs = [ alsa-utils ];

    meta = {
      description = "ASUS Zenbook A16 UX3607OA AudioReach topology";
      license = lib.licenses.bsd3;
      platforms = [ "aarch64-linux" ];
    };
  }
  ''
    m4_source=glymur/GLYMUR-ASUS-Zenbook-A16-UX3607OA.m4
    install -Dm0644 ${topologyFile} \
      "$out/lib/firmware/qcom/glymur/GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin"
    install -d "$out/lib/firmware/qcom/glymur/ASUSTeK"
    ln -sfn ../GLYMUR-ASUS-Zenbook-A16-UX3607OA-tplg.bin \
      "$out/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA-tplg.bin"
    install -Dm0644 ${audioreach-topology.src}/LICENSE.BSD-3-Clause \
      "$out/share/doc/zenbook-ux3607oa-firmware/LICENSE.audioreach-topology"
    install -d "$out/share/zenbook-ux3607oa"
    {
      printf 'audioreach_commit=${audioreach-topology.src.rev}\n'
      alsatplg --version
      (cd ${audioreach-topology.src} && sha256sum "$m4_source")
      sha256sum ${topologyFile}
    } > "$out/share/zenbook-ux3607oa/GLYMUR-A16.build.txt"
  ''
