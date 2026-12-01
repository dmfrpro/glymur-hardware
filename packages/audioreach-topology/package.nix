# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  alsa-utils,
  cmake,
  gitUpdater,
  gnum4,
  python3,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "audioreach-topology";
  version = "1.0.6-unstable-2026-11-27";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "audioreach-topology";
    rev = "592149f12d1606ba905f4a70dfa4d436c3aac160";
    hash = "sha256-f/rrJoKN2KwghDSxEyI1IkZjsrXikGi0nv7EXepYa8o=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    alsa-utils
    cmake
    gnum4
    python3
  ];

  env.FW_LOCATION = "${placeholder "out"}/lib/firmware";

  passthru.updateScript = gitUpdater {
    rev-prefix = "v";
  };

  meta = {
    description = "AudioReach topology files for Qualcomm platforms";
    homepage = "https://github.com/linux-msm/audioreach-topology";
    changelog = "https://github.com/linux-msm/audioreach-topology/commit/${finalAttrs.src.rev}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
  };
})
