# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Relay the OV02C10 front camera from libcamera's software ISP to a
  # v4l2loopback device so apps that only speak V4L2 see a regular webcam.
  # Adapted from omacom/omarchy-pkgs.
  relaydSource =
    "libcamerasrc camera-name=/base/soc@0/cci@ac16000/i2c-bus@1/camera@36 "
    + "contrast=1.25 saturation=1.4 "
    + "! video/x-raw,width=1920,height=1080 "
    + "! videoconvert n-threads=4";
  relaydSink =
    "appsrc name=appsrc caps=video/x-raw,format=NV12,width=1920,height=1080,"
    + "framerate=30/1 ! videoconvert ! v4l2sink name=v4l2sink device=/dev/video50";
in
{
  users.groups.video.members = lib.attrNames (
    lib.filterAttrs (_: user: user.isNormalUser) config.users.users
  );

  services.udev.extraRules = ''
    SUBSYSTEM=="dma_heap", GROUP="video", MODE="0660", TAG+="uaccess"
    KERNEL=="udmabuf", GROUP="video", MODE="0660", TAG+="uaccess"
  '';

  # "Front Camera" loopback device (video_nr=50) filled by v4l2-relayd.
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback video_nr=50 card_label="Front Camera" exclusive_caps=1 max_buffers=4
  '';

  systemd.services.v4l2-relayd = {
    description = "Relay the Zenbook A16 front camera to the Front Camera loopback device";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    unitConfig.ConditionFirmware = "|device-tree-compatible(asus,zenbook-a16-ux3607oa)";
    environment = {
      LIBCAMERA_IPA_CONFIG_PATH = lib.concatStringsSep ":" [
        "${pkgs.zenbook-ux3607oa-libcamera}/share/libcamera/ipa"
        "${pkgs.libcamera}/share/libcamera/ipa"
      ];
      # GStreamer core plugins (coreelements: queue, capsfilter, ...) must be
      # on the path too: GST_PLUGIN_SYSTEM_PATH_1_0 replaces the default.
      GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
        pkgs.gst_all_1.gstreamer
        pkgs.gst_all_1.gst-plugins-base
        pkgs.gst_all_1.gst-plugins-good
        pkgs.libcamera
      ];
    };
    serviceConfig = {
      Type = "simple";
      # Give the OV02C10 a fixed digital gain so indoor picture is not dark.
      ExecStartPre = [ "-${pkgs.zenbook-ux3607oa-support}/bin/zenbook-ux3607oa-camera-gain 2048" ];
      ExecStart = "${pkgs.v4l2-relayd}/bin/v4l2-relayd -i \"${relaydSource}\" -o \"${relaydSink}\"";
      Restart = "always";
      RestartSec = 2;
    };
  };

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
