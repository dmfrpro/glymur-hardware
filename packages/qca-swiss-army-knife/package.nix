# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libpciaccess,
  perl,
  pkg-config,
  python3,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qca-swiss-army-knife";
  version = "0-unstable-2026-11-26";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "qca-swiss-army-knife";
    rev = "52c32927aeef054b9aec78501c2386868c2956a3";
    hash = "sha256-07oFyiUgwxihB3G5E9Ixx/tNNne1CHUlZgoJ/obEYUs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  env.NIX_CFLAGS_COMPILE = "-Wno-return-mismatch";

  nativeBuildInputs = [
    autoreconfHook
    perl
    pkg-config
    python3
  ];

  buildInputs = [ libpciaccess ];

  postPatch = ''
    patchShebangs tools
    substituteInPlace tools/halregdump/Makefile tools/initvals/Makefile \
      --replace-fail 'gcc ' '$(CC) '
  '';

  autoreconfPhase = ''
    runHook preAutoreconf
    (cd tools/edump && autoreconf -f -i -v)
    runHook postAutoreconf
  '';

  configurePhase = ''
    runHook preConfigure
    (cd tools/edump && ./configure --prefix=$out CFLAGS="-std=gnu17")
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    make -C tools/edump
    make -C tools/halregdump CC="$CC"
    make -C tools/initvals CC="$CC"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    make -C tools/edump install
    install -Dm755 tools/halregdump/hal-reg-dump -t $out/bin
    install -Dm755 tools/initvals/initvals -t $out/bin

    for tool in tools/scripts/ath*/*; do
      install -Dm755 "$tool" -T "$out/bin/$(basename "$tool")"
    done

    install -Dm644 tracing/plugins/*.py -t $out/share/qca-swiss-army-knife/tracing/plugins
    install -Dm644 README LICENSE -t $out/share/doc/qca-swiss-army-knife

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Utilities for Qualcomm Atheros wireless driver development";
    homepage = "https://github.com/qualcomm/qca-swiss-army-knife";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
  };
})
