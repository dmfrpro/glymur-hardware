# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.fastrpc;
  dspLibraryPath = lib.concatMapStringsSep ";" (package: "${package}/lib/dsp") cfg.dspPackages;
  dspEnvironment = pkgs.buildEnv {
    name = "fastrpc-dsp";
    paths = cfg.dspPackages;
    pathsToLink = [ "/lib/dsp" ];
  };
  configurationPackage = pkgs.linkFarm "fastrpc-configuration" (
    [
      {
        name = "share/qcom/conf.d/fastrpc.yaml";
        path = pkgs.writeText "fastrpc.yaml" ''
          machines:
            ${cfg.machineName}:
              DSP_LIBRARY_PATH: fastrpc/dsp
        '';
      }
    ]
    ++ map (name: {
      name = "share/qcom/fastrpc/dsp/${name}";
      path = "${dspEnvironment}/lib/dsp";
    }) cfg.domains
  );
  domains = [
    "adsp"
    "cdsp"
    "cdsp1"
    "gdsp0"
    "gdsp1"
    "mdsp"
    "sdsp"
  ];
  listeners = [
    "adsprpcd"
    "adsprpcd@"
    "adsprpcd_audiopd"
    "adsprpcd_audiopd@"
    "cdsprpcd"
    "cdsprpcd@"
    "cdsp1rpcd"
    "gdsp0rpcd"
    "gdsp1rpcd"
    "sdsprpcd"
  ];
in
{
  options.services.fastrpc = {
    enable = lib.mkEnableOption "Qualcomm FastRPC listener services";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.fastrpc;
      defaultText = lib.literalExpression "pkgs.fastrpc";
      description = "FastRPC package providing libraries, listeners, and device rules.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "your-service-user" ];
      description = "Additional users allowed to access FastRPC devices and the system DMA heap.";
    };

    dspPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      apply = lib.unique;
      example = lib.literalExpression "[ pkgs.zenbook-ux3607oa-hexagon-dsp ]";
      description = "Packages whose lib/dsp directories are searched by FastRPC clients and listeners.";
    };

    machineName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "ASUS Zenbook A16 (UX3607OA)";
      description = "Device-tree model used for the FastRPC YAML machine entry.";
    };

    domains = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = domains;
      apply = lib.unique;
      defaultText = lib.literalExpression ''[ "adsp" "cdsp" "cdsp1" "gdsp0" "gdsp1" "mdsp" "sdsp" ]'';
      description = "DSP domains for which the selected packages provide payloads.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.groups.fastrpc.members = lib.unique (
      cfg.users ++ lib.attrNames (lib.filterAttrs (_: user: user.isNormalUser) config.users.users)
    );

    services.udev.packages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    environment.sessionVariables = {
      FASTRPC_FIRMWARE_PATH = lib.mkDefault "${pkgs.zenbook-ux3607oa-firmware}/lib/firmware";
    }
    // lib.optionalAttrs (cfg.dspPackages != [ ]) {
      ADSP_LIBRARY_PATH = lib.mkDefault dspLibraryPath;
      DSP_LIBRARY_PATH = lib.mkDefault dspLibraryPath;
    };

    environment.systemPackages = [
      cfg.package
    ]
    ++ lib.optional (cfg.machineName != null && cfg.dspPackages != [ ]) configurationPackage;
    environment.pathsToLink = [ "/share/qcom" ];

    systemd.services = lib.mkIf (cfg.dspPackages != [ ]) (
      lib.genAttrs listeners (_: {
        environment = {
          ADSP_LIBRARY_PATH = dspLibraryPath;
          DSP_LIBRARY_PATH = dspLibraryPath;
        };
      })
    );
  };
}
