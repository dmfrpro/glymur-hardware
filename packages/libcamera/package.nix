# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ libcamera, fetchpatch }:

libcamera.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./patches/libcamera-hm1092-sensor-helper.patch
    (fetchpatch {
      name = "libcamera-ov02c10-sensor-helper.patch";
      url = "https://patchwork.libcamera.org/patch/28734/mbox/";
      hash = "sha256-J19susepIpAn9sxguAHZsUs7Agi/P6O31gULHaHsvDE=";
    })
  ];
})
