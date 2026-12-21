# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  meson,
  ninja,
  removeReferencesTo,
  writeText,
  llvmPackages_23,
  picolibc,
  arch,
}:

let
  inherit (llvmPackages_23)
    clang-unwrapped
    lld
    llvm
    ;

  crossFile = writeText "hexagon-${arch}-qurt.txt" ''
    [binaries]
    c = ['${clang-unwrapped}/bin/clang', '--target=hexagon-unknown-none-elf', '-m${arch}', '-fPIC', '-G0', '-ffreestanding', '-fno-stack-protector', '-nostdlib', '-fuse-init-array', '-fuse-ld=${lld}/bin/ld.lld']
    ar = '${llvm}/bin/llvm-ar'
    nm = '${llvm}/bin/llvm-nm'
    strip = '${llvm}/bin/llvm-strip'
    objcopy = '${llvm}/bin/llvm-objcopy'

    [host_machine]
    system = 'linux'
    cpu_family = 'hexagon'
    cpu = 'hexagon'
    endian = 'little'

    [properties]
    librt = '-lclang_rt.builtins'
    skip_sanity_check = true
    needs_exe_wrapper = true
    link_spec = '--build-id=none'
    sdata_alignment = '64'
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hexagon-qurt-picolibc-${arch}";
  inherit (picolibc) version src;

  nativeBuildInputs = [
    meson
    ninja
    removeReferencesTo
  ];

  mesonBuildType = "release";
  mesonFlags = [
    "--cross-file=${crossFile}"
    "--libdir=lib/${arch}/G0/pic"
    (lib.mesonOption "specsdir" "none")
    (lib.mesonBool "debug" false)
    (lib.mesonBool "multilib" false)
    (lib.mesonBool "picocrt" false)
    (lib.mesonBool "picocrt-lib" false)
    (lib.mesonBool "semihost" false)
    (lib.mesonBool "posix-console" false)
    (lib.mesonBool "use-stdlib" false)
    (lib.mesonBool "tests" false)
    (lib.mesonBool "native-tests" false)
    (lib.mesonBool "native-math-tests" false)
    (lib.mesonOption "tests-cdefs" "false")
    (lib.mesonBool "initfini-array" true)
    (lib.mesonBool "thread-local-storage" false)
    (lib.mesonBool "enable-malloc" false)
    (lib.mesonOption "os-fallback" "false")
    (lib.mesonBool "freestanding" true)
    (lib.mesonBool "b_staticpic" true)
  ];

  postFixup = ''
    find "$out" -type f -exec remove-references-to -t ${finalAttrs.src} '{}' +
  '';

  meta = {
    description = "Hexagon ${arch} picolibc runtime for QuRT shared libraries";
    license = with lib.licenses; [
      bsd2
      bsd3
    ];
    platforms = lib.platforms.linux;
  };
})
