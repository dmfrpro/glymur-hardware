# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenvNoCC,
  makeWrapper,
  coreutils,
  gawk,
  util-linux,
  v4l-utils,
}:

stdenvNoCC.mkDerivation {
  pname = "zenbook-ux3607oa-support";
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

    install -Dm644 ${./90-asus-zenbook-ux3607oa-power.rules} \
      "$out/lib/udev/rules.d/90-asus-zenbook-ux3607oa-power.rules"
    install -Dm644 ${./99-glymur-leds.rules} \
      "$out/lib/udev/rules.d/99-glymur-leds.rules"

    # Keep the WSA884x SoundWire buses out of runtime suspend so the speaker
    # amps never see a clock stop (see the rule's header comment).
    install -Dm644 ${./60-asus-zenbook-ux3607oa-soundwire.rules} \
      "$out/lib/udev/rules.d/60-asus-zenbook-ux3607oa-soundwire.rules"

    # IR emitter: off on probe, writable by the video group.
    install -Dm644 ${./99-zenbook-ux3607oa-camera.rules} \
      "$out/lib/udev/rules.d/99-zenbook-ux3607oa-camera.rules"
    substituteInPlace "$out/lib/udev/rules.d/99-zenbook-ux3607oa-camera.rules" \
      --replace-fail /bin/chgrp ${coreutils}/bin/chgrp \
      --replace-fail /bin/chmod ${coreutils}/bin/chmod

    install -Dm755 ${./zenbook-ux3607oa-camera-gain} \
      "$out/bin/zenbook-ux3607oa-camera-gain"
    substituteInPlace "$out/bin/zenbook-ux3607oa-camera-gain" \
      --replace-fail /usr/bin/v4l2-ctl ${v4l-utils}/bin/v4l2-ctl

    substituteInPlace "$out/lib/udev/rules.d/99-glymur-leds.rules" \
      --replace-fail /bin/chgrp ${coreutils}/bin/chgrp \
      --replace-fail /bin/chmod ${coreutils}/bin/chmod \
      --replace-fail /usr/bin/v4l2-ctl ${v4l-utils}/bin/v4l2-ctl
  '';
}
