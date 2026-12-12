# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  autoPatchelfHook,
  fastrpc,
  linuxHeaders,
  ncurses,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libqcnpuperf";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "libqcnpuperf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NkRC2RUtgMa3xZgpe8iq1GDp0zTz4y1hefBraHZyKpk=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    autoPatchelfHook
  ];

  buildInputs = [
    fastrpc
    linuxHeaders
    ncurses
  ];

  postPatch = ''
    substituteInPlace qcnpuperf.pc.in \
      --replace-fail 'libdir=@CMAKE_INSTALL_LIBDIR@' 'libdir=@CMAKE_INSTALL_FULL_LIBDIR@' \
      --replace-fail 'includedir=@CMAKE_INSTALL_INCLUDEDIR@' 'includedir=@CMAKE_INSTALL_FULL_INCLUDEDIR@'
  '';

  cmakeFlags = [
    "-DFASTRPC_INCLUDE_DIR=${fastrpc.dev}/include/fastrpc"
    "-DFASTRPC_LIBRARY=${fastrpc.out}/lib/libcdsprpc.so"
    "-DCMAKE_INSTALL_INCLUDEDIR=${placeholder "dev"}/include"
    "-DCMAKE_SKIP_RPATH=ON"
    "-DQCNPU_PERF_BUILD_CLI=ON"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm NPU metrics library and ncurses monitor";
    homepage = "https://github.com/qualcomm/libqcnpuperf";
    license = lib.licenses.bsd3;
    platforms = [ "aarch64-linux" ];
    mainProgram = "qcnpuperf_cli";
  };
})
