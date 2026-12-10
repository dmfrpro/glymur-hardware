# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  alsa-ucm-conf,
  fetchFromGitHub,
}:

alsa-ucm-conf.overrideAttrs (old: {
  version = "1.2.16.1-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "alsa-project";
    repo = "alsa-ucm-conf";
    rev = "4c6515d91fa4d6afded6b6cf0ab7d60735bc62aa";
    hash = "sha256-MchViBfiLFsLmrgs+9E7OKkFpNw7hkvijdzv+MKJJPw=";
  };

  postPatch = (old.postPatch or "") + ''
    install -m0644 ${./GLYMUR-ASUS-Zenbook-A16-UX3607OA-HiFi.conf} \
      ucm2/Qualcomm/glymur/ZenbookA16-HiFi.conf
  '';
})
