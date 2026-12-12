# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  patchelf,
  libyaml,
  libbsd,
  acl,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fastrpc";
  version = "1.0.10";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "fastrpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jW8AwGBOcBpFfNKdDCoQG54sJUVGhL1j41xtklP8xj8=";
  };

  outputs = [
    "out"
    "dev"
  ];

  patches = [
    ./patches/nonsecure-eperm.patch
    ./patches/shell-library-path.patch
    ./patches/procbuf-library-path.patch
    ./patches/healthcheck-firmware-path.patch
    ./patches/udev-program.patch
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    patchelf
  ];

  buildInputs = [
    libyaml
    libbsd
  ];

  postPatch = ''
    substituteInPlace files/60-fastrpc.rules \
      --replace-fail '/bin/setfacl' '${acl}/bin/setfacl'
  '';

  enableParallelBuilding = true;
  configureFlags = [
    "--with-config-base-dir=/etc/qcom"
    "--includedir=${placeholder "dev"}/include"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-udevrulesdir=${placeholder "out"}/lib/udev/rules.d"
    "--with-sysusersdir=${placeholder "out"}/lib/sysusers.d"
  ];

  # The installed test fixtures contain Hexagon ELFs alongside host binaries.
  dontPatchELF = true;
  dontStrip = true;

  doCheck = true;

  postFixup = ''
    for file in "$out"/bin/* "$out"/sbin/*; do
      patchelf --add-rpath "$out/lib" "$file"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm FastRPC userspace libraries and DSP listeners";
    homepage = "https://github.com/qualcomm/fastrpc";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    mainProgram = "fastrpc-healthcheck";
  };
})
