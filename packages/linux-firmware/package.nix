# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ linux-firmware, fetchFromGitLab }:

linux-firmware.overrideAttrs {
  version = "20261129";
  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    rev = "45a6ea8a2bf17b5e02fb13c5e0e4ba975e21f5da";
    hash = "sha256-3M9bL4mOvn50eBXHrPdmiiIcMHYHhlspD5ZyS6elI0c=";
  };
}
