# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  callPackage,
  runCommand,
  picolibc,
  llvmPackages_23,
}:

let
  architectures = [
    "v68"
    "v69"
    "v73"
    "v75"
    "v79"
    "v81"
  ];
  multilibDir = arch: "lib/${arch}/G0/pic";
  compilerRt = lib.genAttrs architectures (arch: callPackage ./compiler-rt.nix { inherit arch; });
  picolibcForArch = lib.genAttrs architectures (arch: callPackage ./picolibc.nix { inherit arch; });
  qurtRuntimes =
    runCommand "hexagon-qurt-runtimes-${picolibc.version}"
      {
        passthru = {
          inherit architectures multilibDir;
          compiler-rt = compilerRt;
          picolibc = picolibcForArch;
          targetTriple = "hexagon-unknown-none-elf";
          sysroot = qurtRuntimes.outPath;
          cc = {
            cc = "${llvmPackages_23.clang-unwrapped}/bin/clang";
            cxx = null;
            targetTriple = "hexagon-unknown-none-elf";
            sysroot = qurtRuntimes.outPath;
            includeDir = "${qurtRuntimes}/include";
            libDir = "${qurtRuntimes}/lib";
            cstdlib = null;
            inherit multilibDir;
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
          };
          tests.sysroot = lib.genAttrs architectures (
            arch: callPackage ./test-sysroot.nix { inherit arch qurtRuntimes; }
          );
        };

        meta = {
          description = "PIC/G0 compiler-rt and picolibc multilib runtimes for Qualcomm QuRT";
          license = with lib.licenses; [
            mit
            ncsa
            bsd2
            bsd3
          ];
          platforms = lib.platforms.linux;
        };
      }
      ''
        mkdir -p $out/lib
        cp -r ${picolibcForArch.v68}/include $out/include
        ${lib.concatMapStringsSep "\n" (arch: ''
          diff -r ${picolibcForArch.v68}/include ${picolibcForArch.${arch}}/include
          mkdir -p $out/${multilibDir arch}
          cp -a ${picolibcForArch.${arch}}/${multilibDir arch}/. $out/${multilibDir arch}/
          chmod -R u+w $out/${multilibDir arch}
          cp -a ${compilerRt.${arch}}/${multilibDir arch}/. $out/${multilibDir arch}/
        '') architectures}
      '';
in
qurtRuntimes
