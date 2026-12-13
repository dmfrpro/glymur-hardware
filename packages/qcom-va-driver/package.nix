# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  autoPatchelfHook,
  patchelf,
  meson,
  ninja,
  pkg-config,
  python3,
  fastrpc,
  qaic,
  glslang,
  libva,
  libdrm,
  libglvnd,
  libgbm,
  vulkan-headers,
  vulkan-loader,
  ncurses,
  zlib,
  ffmpeg-headless,
  gst_all_1,
  nix-update-script,
  withHardwareTests ? false,
}:

let
  hexagon-open-access = fetchurl {
    name = "Hexagon_open_access.Core.19.0.02.Linux-ARM64.tar.gz";
    url = "https://softwarecenter.qualcomm.com/api/download/software/tools/Hexagon_open_access/Linux/ARM64/Debian/19.0.02/Hexagon_open_access.Core.19.0.02.Linux-ARM64.tar.gz";
    hash = "sha256-gvSdjn55QC62/XHyAh6HFPFfxlZCNN6XPa8OSpYs6e0=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "qcom-va-driver";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "radxa-pkg";
    repo = "qcom-va-driver";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wIDy3Jd/9KNZWit1QMeVOqt0cGK+0uizjT+O3P+XUEU=";
  };

  patches = [
    ./patches/system-qaic.patch
  ]
  ++ lib.optionals withHardwareTests [
    ./patches/fastrpc-test-init-mappings.patch
    ./patches/fastrpc-test-exit.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    patchelf
    meson
    ninja
    pkg-config
    python3
    qaic
    glslang
  ];

  buildInputs = [
    fastrpc
    ncurses
    zlib
    libva
    libdrm
    libglvnd
    libgbm
    vulkan-headers
    vulkan-loader
  ]
  ++ lib.optionals withHardwareTests [
    ffmpeg-headless
    gst_all_1.gst-plugins-base
  ];

  postPatch = ''
    mkdir -p subprojects/packagecache
    ln -s ${hexagon-open-access} subprojects/packagecache/Hexagon_open_access.Core.19.0.02.Linux-ARM64.tar.gz
  '';

  postConfigure = ''
    ln -s libedit.so.0.0.72 ../subprojects/hexagon-open-access-19.0.02/Tools/lib/libedit.so.2
    autoPatchelf --no-recurse \
      ../subprojects/hexagon-open-access-19.0.02/Tools/bin \
      ../subprojects/hexagon-open-access-19.0.02/Tools/lib
    patchelf --set-interpreter ${stdenv.cc.libc}/lib/ld-linux-aarch64.so.1 \
      ../subprojects/hexagon-open-access-19.0.02/Tools/bin/clang-19
    ../subprojects/hexagon-open-access-19.0.02/Tools/bin/hexagon-clang --version
  '';

  mesonFlags = [
    "-Dgpu_copy=enabled"
    "-Dcdsp_vpp=enabled"
    "-Dqaic=system"
    "-Dqaic_idl_dir=${qaic}/share/qaic/idl"
    "-Dfastrpc=system"
    "-Dfastrpc_include_dir=${fastrpc.dev}/include/fastrpc"
    "-Dvulkan_vpp=enabled"
    "-Dtests=${lib.boolToString withHardwareTests}"
  ];

  doCheck = true;

  passthru = {
    inherit fastrpc;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "VA-API driver for Qualcomm Iris video hardware";
    homepage = "https://github.com/radxa-pkg/qcom-va-driver";
    license = lib.licenses.mit;
    platforms = [ "aarch64-linux" ];
  };
})
