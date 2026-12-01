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

    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="asus::kbd_backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/leds/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="orange:micmute", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/leds/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="ir:flash*", ATTR{brightness}="0", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/leds/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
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

  systemd.services.v4l2-relayd-zenbook.preStart = lib.mkAfter ''
    for name in /sys/class/video4linux/v4l-subdev*/name; do
      if ${pkgs.gnugrep}/bin/grep -qs '^ov02c10 ' "$name"; then
        dev=''${name%/name}
        dev=''${dev##*/}
        ${pkgs.v4l-utils}/bin/v4l2-ctl -d "/dev/$dev" -c digital_gain=2048
      fi
    done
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
