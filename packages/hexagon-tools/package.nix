# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  cmake,
  meson,
  ninja,
  python3,
  runtimeShell,
  llvmPackages_23,
  picolibc,
}:

let
  inherit (llvmPackages_23)
    clang-unwrapped
    compiler-rt
    lld
    llvm
    ;
in
stdenv.mkDerivation {
  pname = "hexagon-tools";
  inherit (llvm) version;

  nativeBuildInputs = [
    cmake
    meson
    ninja
    python3
  ];

  dontUnpack = true;
  dontConfigure = true;
  enableParallelBuilding = true;

  buildPhase = ''
    runHook preBuild

    for arch in v68 v69 v73 v75 v79 v81; do
      cmake -S ${compiler-rt.src}/compiler-rt -B compiler-rt-$arch -G Ninja \
        -C ${compiler-rt.src}/compiler-rt/cmake/caches/hexagon-builtins-baremetal.cmake \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_SYSTEM_NAME=Generic \
        -DCMAKE_SYSTEM_PROCESSOR=hexagon \
        -DCMAKE_C_COMPILER=${clang-unwrapped}/bin/clang \
        -DCMAKE_CXX_COMPILER=${clang-unwrapped}/bin/clang++ \
        -DCMAKE_ASM_COMPILER=${clang-unwrapped}/bin/clang \
        -DCMAKE_AR=${llvm}/bin/llvm-ar \
        -DCMAKE_NM=${llvm}/bin/llvm-nm \
        -DCMAKE_RANLIB=${llvm}/bin/llvm-ranlib \
        -DCMAKE_C_FLAGS="--target=hexagon-unknown-none-elf -m$arch -ffreestanding -fPIC -G0" \
        -DCMAKE_CXX_FLAGS="--target=hexagon-unknown-none-elf -m$arch -ffreestanding -fPIC -G0" \
        -DCMAKE_ASM_FLAGS="--target=hexagon-unknown-none-elf -m$arch -fPIC -G0" \
        -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY \
        -DCOMPILER_RT_STANDALONE_BUILD=ON \
        -DCOMPILER_RT_DEFAULT_TARGET_ONLY=ON \
        -UCOMPILER_RT_DEFAULT_TARGET_TRIPLE \
        -DCOMPILER_RT_BUILD_CRT=OFF \
        -DCOMPILER_RT_BUILTINS_ENABLE_PIC=ON \
        -DCOMPILER_RT_BUILTINS_HIDE_SYMBOLS=OFF
      cmake --build compiler-rt-$arch --target builtins
      install -Dm644 \
        compiler-rt-$arch/lib/hexagon-unknown-none-elf/libclang_rt.builtins.a \
        $out/target/hexagon/lib/$arch/G0/pic/libclang_rt.builtins.a

      cat > cross-$arch.txt <<EOF
    [binaries]
    c = ['${clang-unwrapped}/bin/clang', '--target=hexagon-unknown-none-elf', '-m$arch', '-fPIC', '-G0', '-ffreestanding', '-fno-stack-protector', '-nostdlib', '-fuse-init-array', '-fuse-ld=${lld}/bin/ld.lld', '-L$out/target/hexagon/lib/$arch/G0/pic']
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
    EOF

      meson setup picolibc-$arch ${picolibc.src} \
        --cross-file cross-$arch.txt \
        --prefix=$out/target/hexagon \
        --libdir=lib/$arch/G0/pic \
        --includedir=include \
        -Dspecsdir=none \
        -Dmultilib=false \
        -Dpicocrt=false \
        -Dpicocrt-lib=false \
        -Dsemihost=false \
        -Dposix-console=false \
        -Duse-stdlib=false \
        -Dtests=false \
        -Dnative-tests=false \
        -Dnative-math-tests=false \
        -Dtests-cdefs=false \
        -Dinitfini-array=true \
        -Dthread-local-storage=false \
        -Denable-malloc=false \
        -Dos-fallback=false \
        -Dfreestanding=true \
        -Db_staticpic=true
      meson compile -C picolibc-$arch
      meson install -C picolibc-$arch
    done

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cat > $out/bin/hexagon-clang <<EOF
    #!${runtimeShell}
    arch=v68
    link=1
    for arg in "\$@"; do
      case "\$arg" in
        -mv68|-mv69|-mv73|-mv75|-mv79|-mv81)
          arch=\''${arg#-m}
          ;;
        -c|-S|-E|-print-resource-dir|--version)
          link=0
          ;;
      esac
    done
    if [ "\$link" -eq 1 ]; then
      set -- "\$@" -nostdlib "-L$out/target/hexagon/lib/\$arch/G0/pic" \
        -Wl,-z,norelro -Wl,-z,separate-loadable-segments -Wl,-z,max-page-size=4096 \
        -Wl,--no-rosegment -Wl,--hash-style=sysv -lclang_rt.builtins
      exec ${clang-unwrapped}/bin/clang --target=hexagon-unknown-none-elf \
        -fuse-ld=${lld}/bin/ld.lld "\$@"
    fi
    exec ${clang-unwrapped}/bin/clang --target=hexagon-unknown-none-elf "\$@"
    EOF
    chmod +x $out/bin/hexagon-clang
    $out/bin/hexagon-clang --version

    runHook postInstall
  '';

  meta = {
    description = "LLVM Hexagon compiler wrapper with picolibc and compiler-rt";
    license = with lib.licenses; [
      mit
      ncsa
      bsd2
      bsd3
    ];
    platforms = lib.platforms.linux;
  };
}
