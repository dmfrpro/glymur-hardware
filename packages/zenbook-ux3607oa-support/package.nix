# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  fetchFromGitHub,
  makeWrapper,
  alsa-ucm-conf,
  coreutils,
  gawk,
  util-linux,
  v4l-utils,
}:

alsa-ucm-conf.overrideAttrs (old: {
  pname = "zenbook-ux3607oa-support";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "alsa-project";
    repo = "alsa-ucm-conf";
    rev = "29b8a4fa1d2711899bfa967060dfba9c47139783";
    hash = "sha256-T54dgW2+r6IdACXU140BUzv+3YgNs4Rmgj5LkI5Ndag=";
  };

  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ makeWrapper ];

  postPatch = (old.postPatch or "") + ''
    substituteInPlace ucm2/Qualcomm/glymur/ZenbookA16-HiFi.conf \
      --replace-fail 'Format S32_LE' 'Format S16_LE'
  '';

  # Tweak files adapted from omacom/omarchy-pkgs (MIT, SPDX headers in-tree).
  postInstall = (old.postInstall or "") + ''
    install -Dm644 ${./HiFi.conf} \
      "$out/share/alsa/ucm2/Qualcomm/zenbook-ux3607oa/HiFi.conf"
    install -Dm644 ${./ucm.conf} \
      "$out/share/alsa/ucm2/conf.d/glymur/glymur.conf"

    for name in \
        GLYMUR-A16.conf \
        GLYMUR-ASUS-Zenbook-A16-UX3607O.conf \
        GLYMUR-ASUS-Zenbook-A16-UX3607OA.conf \
        ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA.conf
    do
        ln -sfn glymur.conf "$out/share/alsa/ucm2/conf.d/glymur/$name"
    done

    for name in \
        GLYMURASUSZenbo.conf \
        GLYMUR-ASUS-Zenbook-A16-UX3607O.conf \
        GLYMUR-ASUS-Zenbook-A16-UX3607OA.conf
    do
        install -d "$out/share/alsa/ucm2/conf.d/GLYMURASUSZenbo"
        ln -sfn ../glymur/glymur.conf "$out/share/alsa/ucm2/conf.d/GLYMURASUSZenbo/$name"
    done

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
})
