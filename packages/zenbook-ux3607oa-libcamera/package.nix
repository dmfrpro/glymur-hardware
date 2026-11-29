# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ runCommand }:

runCommand "zenbook-ux3607oa-libcamera-ipa-1" { } ''
  install -Dm444 ${./ov02c10.yaml} "$out/share/libcamera/ipa/softisp/ov02c10.yaml"
  install -Dm444 ${./hm1092.yaml} "$out/share/libcamera/ipa/softisp/hm1092.yaml"
''
