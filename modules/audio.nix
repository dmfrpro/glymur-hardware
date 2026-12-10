# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ pkgs, ... }:
{
  # AudioReach can miss its boot-time initialization command. Select the UCM
  # verb before WirePlumber probes the PCMs; otherwise every open fails EINVAL.
  systemd.user.services.wireplumber.serviceConfig.ExecStartPre =
    "${pkgs.alsa-utils}/bin/alsaucm -c hw:0 set _verb HiFi";

  services.udev.extraRules = ''
    ACTION=="add|bind", SUBSYSTEM=="platform", ENV{OF_COMPATIBLE_0}=="qcom,soundwire-v3.1.0", \
      KERNEL=="6c80000.soundwire|6ca0000.soundwire", \
      ATTR{[dmi/id]board_name}=="UX3607OA", ATTR{power/control}="on"
  '';

  services.pipewire.wireplumber = {
    extraConfig."51-a16-audio" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
            }
          ];
          actions."update-props" = {
            "api.alsa.use-acp" = false;
            "api.alsa.use-ucm" = true;
          };
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "0";
            }
          ];
          actions."update-props" = {
            "node.nick" = "Speaker";
            "session.suspend-timeout-seconds" = 2;
            "audio.channels" = 4;
            "audio.position" = "FL,FR,RL,RR";
            "channelmix.upmix" = true;
            "channelmix.upmix-method" = "simple";
          };
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "1";
            }
          ];
          actions."update-props"."node.nick" = "Microphone";
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "2";
            }
          ];
          actions."update-props" = {
            "node.nick" = "HDMI0 (USB-C)";
            "session.suspend-timeout-seconds" = 2;
          };
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "3";
            }
          ];
          actions."update-props" = {
            "node.nick" = "HDMI1 (USB-C)";
            "session.suspend-timeout-seconds" = 2;
          };
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "4";
            }
          ];
          actions."update-props" = {
            "node.nick" = "Headphones";
            "session.suspend-timeout-seconds" = 2;
          };
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "5";
            }
          ];
          actions."update-props"."node.nick" = "Headset microphone";
        }
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
              "api.alsa.pcm.device" = "6";
            }
          ];
          actions."update-props" = {
            "node.nick" = "HDMI2 (onboard)";
            "session.suspend-timeout-seconds" = 2;
          };
        }
      ];
    };

    # The speaker volume is four WSA884x "PA Volume" controls, which do not
    # change the output on this board, so the range they covered did nothing.
    # Use software volume instead. Adapted from omacom/omarchy-pkgs.
    extraConfig."60-a16-soft-volume" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            {
              "api.alsa.card.longname" = "ASUSTeKCOMPUTERINC.-ZenbookA16UX3607OA-1.0-UX3607OA";
            }
          ];
          actions."update-props" = {
            "api.alsa.soft-mixer" = true;
          };
        }
      ];
    };
  };
}
