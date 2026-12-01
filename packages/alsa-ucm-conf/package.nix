# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  alsa-ucm-conf,
  fetchFromGitHub,
  fetchpatch,
}:

alsa-ucm-conf.overrideAttrs (old: {
  version = "1.2.16.1-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "alsa-project";
    repo = "alsa-ucm-conf";
    rev = "4c6515d91fa4d6afded6b6cf0ab7d60735bc62aa";
    hash = "sha256-MchViBfiLFsLmrgs+9E7OKkFpNw7hkvijdzv+MKJJPw=";
  };

  patches = (old.patches or [ ]) ++ [
    (fetchpatch {
      name = "alsa-ucm-conf-a16-displayport-headset.patch";
      url = "https://github.com/alsa-project/alsa-ucm-conf/commit/cc65d9242e02f974ba45c3116020488392d6cded.patch";
      hash = "sha256-sZWgi17esZDJjMJ+XN4K1+8BNXK7NYgrpvuK/zOdogk=";
    })
  ];

  postPatch = (old.postPatch or "") + ''
    substituteInPlace ucm2/Qualcomm/glymur/ZenbookA16-HiFi.conf \
      --replace-fail 'Format S32_LE' 'Format S16_LE'
  '';
})
