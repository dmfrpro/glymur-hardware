# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  cmake,
  ninja,
  python3,
  removeReferencesTo,
  llvmPackages_23,
  arch,
}:

let
  inherit (llvmPackages_23)
    clang-unwrapped
    compiler-rt
    llvm
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hexagon-qurt-compiler-rt-${arch}";
  inherit (llvm) version;

  inherit (compiler-rt) src;
  sourceRoot = "${finalAttrs.src.name}/compiler-rt";

  nativeBuildInputs = [
    cmake
    ninja
    python3
    removeReferencesTo
  ];

  cmakeFlags = [
    "-C${finalAttrs.src}/compiler-rt/cmake/caches/hexagon-builtins-baremetal.cmake"
    "-UCOMPILER_RT_DEFAULT_TARGET_TRIPLE"
    (lib.cmakeFeature "CMAKE_BUILD_TYPE" "Release")
    (lib.cmakeFeature "CMAKE_SYSTEM_NAME" "Generic")
    (lib.cmakeFeature "CMAKE_SYSTEM_PROCESSOR" "hexagon")
    (lib.cmakeFeature "CMAKE_C_COMPILER" "${clang-unwrapped}/bin/clang")
    (lib.cmakeFeature "CMAKE_CXX_COMPILER" "${clang-unwrapped}/bin/clang++")
    (lib.cmakeFeature "CMAKE_ASM_COMPILER" "${clang-unwrapped}/bin/clang")
    (lib.cmakeFeature "CMAKE_AR" "${llvm}/bin/llvm-ar")
    (lib.cmakeFeature "CMAKE_NM" "${llvm}/bin/llvm-nm")
    (lib.cmakeFeature "CMAKE_RANLIB" "${llvm}/bin/llvm-ranlib")
    (lib.cmakeFeature "CMAKE_C_FLAGS" "--target=hexagon-unknown-none-elf -m${arch} -ffreestanding -fPIC -G0")
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "--target=hexagon-unknown-none-elf -m${arch} -ffreestanding -fPIC -G0")
    (lib.cmakeFeature "CMAKE_ASM_FLAGS" "--target=hexagon-unknown-none-elf -m${arch} -fPIC -G0")
    (lib.cmakeFeature "CMAKE_TRY_COMPILE_TARGET_TYPE" "STATIC_LIBRARY")
    (lib.cmakeBool "COMPILER_RT_STANDALONE_BUILD" true)
    (lib.cmakeBool "COMPILER_RT_DEFAULT_TARGET_ONLY" true)
    (lib.cmakeBool "COMPILER_RT_BUILD_CRT" false)
    (lib.cmakeBool "COMPILER_RT_BUILTINS_ENABLE_PIC" true)
    (lib.cmakeBool "COMPILER_RT_BUILTINS_HIDE_SYMBOLS" false)
  ];

  buildFlags = [ "builtins" ];
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 lib/hexagon-unknown-none-elf/libclang_rt.builtins.a \
      $out/lib/${arch}/G0/pic/libclang_rt.builtins.a
    runHook postInstall
  '';

  postFixup = ''
    find "$out" -type f -exec remove-references-to -t ${finalAttrs.src} '{}' +
  '';

  meta = {
    description = "Hexagon ${arch} compiler-rt builtins for QuRT shared libraries";
    license = with lib.licenses; [
      mit
      ncsa
    ];
    platforms = lib.platforms.linux;
  };
})
