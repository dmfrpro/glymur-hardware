# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.alsa-utils ];

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.udev.extraRules = ''
    ACTION=="add|bind", SUBSYSTEM=="platform", ENV{OF_COMPATIBLE_0}=="qcom,soundwire-v3.1.0", \
      KERNEL=="6c80000.soundwire|6ca0000.soundwire", \
      ATTR{[dmi/id]board_name}=="UX3607OA", ATTR{power/control}="on"
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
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
              "session.suspend-timeout-seconds" = 2;
              "audio.channels" = 4;
              "audio.position" = "FL,FR,RL,RR";
              "channelmix.upmix" = true;
              "channelmix.upmix-method" = "simple";
            };
          }
          {
            matches = [
              { "node.name" = "~alsa_output.platform-sound.*HDMI.*"; }
            ];
            actions."update-props" = {
              "session.suspend-timeout-seconds" = 1;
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
  };
}
