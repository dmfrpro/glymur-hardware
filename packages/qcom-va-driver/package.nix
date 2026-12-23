# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  meson,
  ninja,
  pkg-config,
  python3,
  llvmPackages_23,
  fastrpc,
  qaic,
  hexagon-tools,
  hexagonCc ? {
    cc = "${llvmPackages_23.clang-unwrapped}/bin/clang";
    cxx = null;
    targetTriple = "hexagon-unknown-none-elf";
    sysroot = "${hexagon-tools}/target/hexagon";
    includeDir = "${hexagon-tools}/target/hexagon/include";
    libDir = "${hexagon-tools}/target/hexagon/lib";
    cstdlib = null;
    multilibDir = arch: "lib/${arch}/G0/pic";
    extraCompileFlags = [ ];
    extraLinkFlags = [
      "--ld-path=${llvmPackages_23.lld}/bin/ld.lld"
      "-nostdlib"
      "-lclang_rt.builtins"
      "-Wl,-z,norelro"
      "-Wl,-z,separate-loadable-segments"
      "-Wl,-z,max-page-size=4096"
      "-Wl,--no-rosegment"
      "-Wl,--hash-style=sysv"
    ];
    hasCxx = false;
    hexagonSdk = null;
  },
  glslang,
  libva,
  libdrm,
  libglvnd,
  libgbm,
  vulkan-headers,
  vulkan-loader,
  ffmpeg-headless,
  gst_all_1,
  nix-update-script,
  withHardwareTests ? false,
}:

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
    (fetchpatch {
      name = "qcom-va-driver-system-toolchain.patch";
      url = "https://github.com/radxa-pkg/qcom-va-driver/pull/17.patch";
      hash = "sha256-sjqqwIcfulZ++fEnbl+MhpIa6gRPp+n8953C09JZwPY=";
    })
  ]
  ++ lib.optionals withHardwareTests [
    (fetchpatch {
      name = "qcom-va-driver-live-fastrpc-mappings.patch";
      url = "https://github.com/radxa-pkg/qcom-va-driver/pull/18.patch";
      hash = "sha256-QQNJstvuveaGAH2qRF/y2hakNlTWK/UmdDwhNvq2r1A=";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3
    qaic
    glslang
  ];

  buildInputs = [
    fastrpc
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

  mesonFlags = [
    "-Dgpu_copy=enabled"
    "-Dcdsp_vpp=enabled"
    "-Dqaic=system"
    "-Dqaic_idl_dir=${qaic}/share/qaic/idl"
    "-Dhexagon=system"
    "-Dhexagon_cc=${hexagonCc.cc}"
    "-Dhexagon_target=${hexagonCc.targetTriple}"
    "-Dhexagon_include_dir=${hexagonCc.includeDir}"
    "-Dhexagon_lib_dir=${hexagonCc.libDir}"
    "-Dhexagon_multilib_dir=${lib.removePrefix "lib/" (hexagonCc.multilibDir "@ARCH@")}"
    "-Dhexagon_compile_flags=${lib.concatStringsSep ";" hexagonCc.extraCompileFlags}"
    "-Dhexagon_link_flags=${lib.concatStringsSep ";" hexagonCc.extraLinkFlags}"
    "-Dfastrpc=system"
    "-Dfastrpc_include_dir=${fastrpc.dev}/include/fastrpc"
    "-Dvulkan_vpp=enabled"
    "-Dtests=${lib.boolToString withHardwareTests}"
  ]
  ++ lib.optionals (hexagonCc.cstdlib != null) [
    "-Dhexagon_cstdlib=${hexagonCc.cstdlib}"
  ];

  postCheck = ''
    for arch in v68 v69 v73 v75 v79 v81; do
      skeleton="src/cdsp/vpp_''${arch}_skel.so"
      ${llvmPackages_23.llvm}/bin/llvm-readelf -h "$skeleton" | grep -q 'Machine:.*Qualcomm Hexagon'
      ${llvmPackages_23.llvm}/bin/llvm-readelf -h "$skeleton" | grep -q "Flags:.*0x''${arch#v}"
      ${llvmPackages_23.llvm}/bin/llvm-readelf -d "$skeleton" | grep -q "Library soname: \[vpp_''${arch}_skel.so\]"

      undefined=$(${llvmPackages_23.llvm}/bin/llvm-nm -u "$skeleton")
      for symbol in __wrap_malloc __wrap_calloc __wrap_free __wrap_memalign; do
        grep -q " U $symbol$" <<<"$undefined"
      done
      if grep -Eq ' U (malloc|calloc|free|realloc|memalign)$' <<<"$undefined"; then
        echo "Unwrapped allocation reference in $skeleton" >&2
        exit 1
      fi
    done
  '';

  postFixup = ''
    for skeleton in "$out"/lib/dsp/cdsp/qcom-va-driver/*.so; do
      ${llvmPackages_23.llvm}/bin/llvm-objcopy --remove-section=.comment "$skeleton"
    done
  '';

  doCheck = true;

  passthru = {
    inherit fastrpc hexagonCc;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "VA-API driver for Qualcomm Iris video hardware";
    homepage = "https://github.com/radxa-pkg/qcom-va-driver";
    license = lib.licenses.mit;
    platforms = [ "aarch64-linux" ];
  };
})
