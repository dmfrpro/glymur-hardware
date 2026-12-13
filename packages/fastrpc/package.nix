# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  pkg-config,
  acl,
  libbsd,
  libyaml,
  runtimeShell,
  zenbook-ux3607oa-firmware,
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
    ./patches/fastrpc-queue-monitor.patch
    (fetchpatch {
      name = "fastrpc-firmware-base-dir.patch";
      url = "https://github.com/qualcomm/fastrpc/pull/443.patch";
      hash = "sha256-pSjDUDMlPmRlhLPxYS4t0JgK9u14bmJPcgiI8ckCcGM=";
    })
    (fetchpatch {
      name = "fastrpc-udev-rules-escaping.patch";
      url = "https://github.com/qualcomm/fastrpc/pull/441.patch";
      hash = "sha256-/l5sFYZgl3EbzWsWt6/eahWKvk5gSKGGmCPLzC8BgDM=";
    })
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libbsd
    libyaml
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace files/60-fastrpc.rules \
      --replace-fail "/bin/setfacl" "${lib.getExe' acl "setfacl"}" \
      --replace-fail "/bin/sh" "${runtimeShell}"
  '';

  preAutoreconf = ''
    mkdir -p m4
  '';

  configureFlags = [
    "--sbindir=${placeholder "out"}/bin"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-udevrulesdir=${placeholder "out"}/lib/udev/rules.d"
    "--with-sysusersdir=${placeholder "out"}/lib/sysusers.d"
    "--with-config-base-dir=/run/current-system/sw/share/qcom"
    "--with-firmware-base-dir=${zenbook-ux3607oa-firmware}/lib/firmware"
    "--includedir=${placeholder "dev"}/include"
  ];

  enableParallelBuilding = true;

  # The installed test fixtures contain Hexagon ELFs alongside host binaries.
  dontPatchELF = true;
  dontStrip = true;

  doCheck = true;

  # The daemons and tools dlopen listener and RPC libraries without direct
  # DT_NEEDED entries, so keep $out/lib in RUNPATH.
  postFixup = ''
    for bin in adsprpcd cdsprpcd sdsprpcd gdsprpcd fastrpc_test fastrpc-healthcheck; do
      patchelf --add-rpath "$out/lib" "$out/bin/$bin"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm FastRPC userspace libraries and DSP listeners";
    homepage = "https://github.com/qualcomm/fastrpc";
    changelog = "https://github.com/qualcomm/fastrpc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    mainProgram = "fastrpc-healthcheck";
  };
})
