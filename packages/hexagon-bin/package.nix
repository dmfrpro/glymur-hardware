# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  patchelf,
  ncurses,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hexagon-bin";
  version = "19.0.02";

  src = fetchurl {
    url = "https://softwarecenter.qualcomm.com/api/download/software/tools/Hexagon_open_access/Linux/ARM64/Debian/${finalAttrs.version}/Hexagon_open_access.Core.${finalAttrs.version}.Linux-ARM64.tar.gz";
    hash = "sha256-gvSdjn55QC62/XHyAh6HFPFfxlZCNN6XPa8OSpYs6e0=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    patchelf
  ];
  buildInputs = [
    ncurses
    stdenv.cc.cc.lib
    zlib
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontAutoPatchelf = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    tar -xzf "$src" -C "$out" Tools
    runHook postInstall
  '';

  postFixup = ''
    ln -s libedit.so.0.0.72 "$out/Tools/lib/libedit.so.2"
    autoPatchelf --no-recurse "$out/Tools/bin" "$out/Tools/lib"
    patchelf --set-interpreter ${stdenv.cc.libc}/lib/ld-linux-aarch64.so.1 \
      "$out/Tools/bin/clang-19"
  '';

  passthru.cc = {
    cc = "${finalAttrs.finalPackage}/Tools/bin/hexagon-clang";
    cxx = "${finalAttrs.finalPackage}/Tools/bin/hexagon-clang++";
    targetTriple = "hexagon";
    sysroot = "${finalAttrs.finalPackage}/Tools/target/hexagon";
    includeDir = "${finalAttrs.finalPackage}/Tools/target/hexagon/include";
    libDir = "${finalAttrs.finalPackage}/Tools/target/hexagon/lib";
    cstdlib = null;
    multilibDir = arch: "lib/${arch}/G0/pic";
    extraCompileFlags = [ ];
    extraLinkFlags = [ ];
    hasCxx = true;
    hexagonSdk = null;
  };

  meta = {
    description = "Qualcomm Hexagon Open Access compiler and target runtime";
    homepage = "https://softwarecenter.qualcomm.com/catalog/item/Hexagon_open_access";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" ];
  };
})
