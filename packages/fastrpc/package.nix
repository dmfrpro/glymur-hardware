# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  pkg-config,
  acl,
  libbsd,
  libyaml,
  runCommandCC,
  udevCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fastrpc";
  version = "1.0.10";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "fastrpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jW8AwGBOcBpFfNKdDCoQG54sJUVGhL1j41xtklP8xj8=";
  };

  outputs = [
    "out"
    "dev"
  ];

  patches = [
    ./patches/nonsecure-eperm.patch
    ./patches/shell-library-path.patch
    ./patches/procbuf-library-path.patch
    ./patches/fastrpc-queue-monitor.patch
    ./patches/disable-udev-autostart.patch
    (fetchpatch {
      name = "fastrpc-firmware-base-dir.patch";
      url = "https://github.com/qualcomm/fastrpc/pull/443.patch";
      hash = "sha256-pSjDUDMlPmRlhLPxYS4t0JgK9u14bmJPcgiI8ckCcGM=";
    })
    (fetchpatch {
      name = "fastrpc-fork-watcher-owner.patch";
      url = "https://github.com/qualcomm/fastrpc/commit/ea74cf4b1551e8182e5b13ea34acde81494ec0e4.patch";
      hash = "sha256-+l+Xxnx2313xZjtUHsnQKEGTdw1pfk+XU+qyyCxsoVA=";
    })
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    udevCheckHook
  ];

  buildInputs = [
    libbsd
    libyaml
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace files/60-fastrpc.rules \
      --replace-fail "/bin/setfacl" "${lib.getExe' acl "setfacl"}"
  '';

  preAutoreconf = ''
    mkdir -p m4
  '';

  configureFlags = [
    "--sbindir=${placeholder "out"}/bin"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-udevrulesdir=${placeholder "out"}/lib/udev/rules.d"
    "--with-sysusersdir=${placeholder "out"}/lib/sysusers.d"
    "--with-config-base-dir=/etc/qcom"
    "--with-firmware-base-dir=/run/current-system/firmware"
  ];

  enableParallelBuilding = true;

  # Install the Hexagon test payloads after host ELF fixups. They have no
  # section headers and cannot be processed by patchelf.
  installFlags = [ "nobase_dist_testdsp_DATA=" ];

  postFixup = ''
    make -C test install-nobase_dist_testdspDATA

    # Daemons and tools dlopen listeners and test plugins without direct
    # DT_NEEDED entries, so keep $out/lib in RUNPATH.
    patchelf --add-rpath "$out/lib" \
      "$out"/bin/*dsprpcd \
      "$out/bin/fastrpc_test" \
      "$out/bin/fastrpc-healthcheck" \
      "$out"/lib/fastrpc_test/*.so
  '';

  doCheck = true;
  doInstallCheck = true;

  passthru = {
    tests.consumer =
      runCommandCC "fastrpc-consumer"
        {
          buildInputs = [ finalAttrs.finalPackage ];
          strictDeps = true;
        }
        ''
          cat > test.c <<'EOF'
          #include <fastrpc/remote.h>
          #include <fastrpc/rpcmem.h>

          int main(void) {
            // Ordinary stack memory has no DMA buffer file descriptor.
            int local;
            return rpcmem_to_fd(&local) != -1;
          }
          EOF
          for lib in adsprpc cdsprpc sdsprpc; do
            $CC test.c -l"$lib" -o test
            ${lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) "./test"}
          done
          touch "$out"
        '';
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Qualcomm FastRPC libraries, DSP RPC daemons, and tools for Hexagon DSPs";
    homepage = "https://github.com/qualcomm/fastrpc";
    changelog = "https://github.com/qualcomm/fastrpc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # AArch64 and Hexagon test libraries
    ];
    platforms = [ "aarch64-linux" ];
    mainProgram = "fastrpc-healthcheck";
  };
})
