# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Adapted from omacom/omarchy-pkgs.
  relaydSource =
    "libcamerasrc camera-name=/base/soc@0/cci@ac16000/i2c-bus@1/camera@36 "
    + "contrast=1.25 saturation=1.4 "
    + "! video/x-raw,width=1920,height=1080 "
    + "! videoconvert n-threads=4";
in
{
  users.groups.video.members = lib.attrNames (
    lib.filterAttrs (_: user: user.isNormalUser) config.users.users
  );

  services.udev.extraRules = ''
    SUBSYSTEM=="dma_heap", GROUP="video", MODE="0660", TAG+="uaccess"
    KERNEL=="udmabuf", GROUP="video", MODE="0660", TAG+="uaccess"
  '';

  services.v4l2-relayd.instances.zenbook = {
    enable = true;
    cardLabel = "Front Camera";
    bufferCount = 4;
    extraPackages = [ pkgs.libcamera ];
    input = {
      pipeline = relaydSource;
      format = "NV12";
      width = 1920;
      height = 1080;
    };
    output.format = "NV12";
  };

  # Give the OV02C10 a fixed digital gain so indoor picture is not dark.
  systemd.services.v4l2-relayd-zenbook.preStart = lib.mkAfter ''
    ${pkgs.zenbook-ux3607oa-support}/bin/zenbook-ux3607oa-camera-gain 2048
  '';

  # The relay owns the front camera and the IR sensor is not user-facing, so
  # hide both libcamera sensors and the raw CAMSS/ISP capture nodes from
  # camera pickers. The loopback device is unaffected (different bus path).
  services.pipewire.wireplumber.extraConfig."50-zenbook-ux3607oa-cameras" = {
    "monitor.libcamera.rules" = [
      {
        matches = [
          { "api.libcamera.path" = "/base/soc@0/cci@ac15000/i2c-bus@0/camera@24"; }
          { "api.libcamera.path" = "/base/soc@0/cci@ac16000/i2c-bus@1/camera@36"; }
        ];
        actions."update-props"."device.disabled" = true;
      }
    ];
    "monitor.v4l2.rules" = [
      {
        matches = [ { "device.bus-path" = "platform-acb6000.isp"; } ];
        actions."update-props"."device.disabled" = true;
      }
    ];
  };
}
