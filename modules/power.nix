# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.resumeDevice = lib.mkIf (
    builtins.length config.swapDevices == 1
  ) (builtins.head config.swapDevices).device;

  boot.kernelParams = [
    "mem_sleep_default=s2idle"
    "asus_glymur_ec.fan_profile=2"
  ];

  services.logind.settings.Login.SleepOperation = "suspend";

  environment.etc."systemd/system-sleep/zenbook-ux3607oa-sleep" = {
    source = "${pkgs.zenbook-ux3607oa-sleep}/bin/zenbook-ux3607oa-sleep";
    mode = "0755";
  };
  services.udev.extraRules = ''
    ATTR{[dmi/id]board_name}=="UX3607OA", GOTO="zenbook_a16_power_start"
    GOTO="zenbook_a16_power_end"
    LABEL="zenbook_a16_power_start"

    ACTION=="add|change", SUBSYSTEM=="devfreq", KERNEL=="ddr|ddr-qos|llcc", \
      ATTR{polling_interval}="0"

    ACTION=="add|bind|change", SUBSYSTEM=="platform", DRIVER=="dwc3-qcom", \
      ATTR{power/control}="auto", ATTR{power/autosuspend_delay_ms}="200"
    ACTION=="add|bind|change", SUBSYSTEM=="platform", DRIVER=="xhci-hcd", \
      ATTR{power/control}="auto"
    ACTION=="add|bind|change", SUBSYSTEM=="platform", DRIVER=="qcom-qmp-combo-phy|qcom-qmp-usb-phy", \
      ATTR{power/control}="auto"

    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="0329", \
      ATTR{power/control}="auto", ATTR{power/autosuspend_delay_ms}="200"
    ACTION=="add|bind|change", SUBSYSTEM=="scsi", ENV{DEVTYPE}=="scsi_device", \
      ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="0329", \
      ATTR{power/control}="auto", ATTR{power/autosuspend_delay_ms}="200"
    ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", \
      ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="0329", \
      ATTR{events_poll_msecs}="15000"

    ACTION=="add|bind|change", SUBSYSTEM=="pci", KERNEL=="0004:00:00.0|0004:01:00.0", \
      ATTR{power/wakeup}="disabled"

    LABEL="zenbook_a16_power_end"
  '';
}
