# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  runCommand,
  writeText,
  llvmPackages_23,
  qurtRuntimes,
  arch,
}:

let
  inherit (llvmPackages_23)
    clang-unwrapped
    lld
    ;
  multilibDir = qurtRuntimes.multilibDir arch;
  source = writeText "hexagon-qurt-smoke.c" ''
    #include <stdio.h>

    int hexagon_qurt_smoke(char *buf, size_t size) {
      return snprintf(buf, size, "%s", "hexagon-ok");
    }
  '';
in
runCommand "hexagon-qurt-sysroot-${arch}"
  {
    nativeBuildInputs = [
      clang-unwrapped
      lld
    ];
  }
  ''
    common=(
      ${clang-unwrapped}/bin/clang
      --target=${qurtRuntimes.targetTriple}
      -m${arch}
      -fPIC
      -G0
      --ld-path=${lld}/bin/ld.lld
    )

    libc=${qurtRuntimes.sysroot}/${multilibDir}/libc.a
    builtinsLib=${qurtRuntimes.sysroot}/${multilibDir}/libclang_rt.builtins.a
    test -f "$libc"
    test -f "$builtinsLib"

    mkdir -p $out
    "''${common[@]}" -nostdlib -shared ${source} -o $out/smoke-${arch}.so \
      -isystem ${qurtRuntimes.sysroot}/include -L${qurtRuntimes.sysroot}/${multilibDir} \
      -lc -lclang_rt.builtins
  ''
