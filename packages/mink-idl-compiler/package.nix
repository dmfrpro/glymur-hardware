# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mink-idl-compiler";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "mink-idl-compiler";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dPPSgI83XuiFOvmWfUkxsTXHjNNgJ+oknFI6+HlLkJM=";
  };

  cargoLock.lockFile = finalAttrs.src + "/Cargo.lock";
  cargoBuildFlags = [
    "--package"
    "idlc"
  ];

  doCheck = true;
  cargoTestFlags = [ "--workspace" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compiler for Qualcomm Mink interface definitions";
    homepage = "https://github.com/qualcomm/mink-idl-compiler";
    changelog = "https://github.com/qualcomm/mink-idl-compiler/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    mainProgram = "idlc";
  };
})
