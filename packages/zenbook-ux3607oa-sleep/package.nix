# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenvNoCC,
  makeWrapper,
  coreutils,
  gawk,
  util-linux,
}:

stdenvNoCC.mkDerivation {
  pname = "zenbook-ux3607oa-sleep";
  version = "0-unstable-2026-11-28";

  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    install -Dm755 ${./zenbook-ux3607oa-sleep} \
      "$out/bin/zenbook-ux3607oa-sleep"
    patchShebangs "$out/bin/zenbook-ux3607oa-sleep"
    wrapProgram "$out/bin/zenbook-ux3607oa-sleep" \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          gawk
          util-linux
        ]
      }
  '';
}
