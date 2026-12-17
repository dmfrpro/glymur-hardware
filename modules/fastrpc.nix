# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.fastrpc;

  rootDaemonUnits = {
    adsp = "adsprpcd";
    cdsp = "cdsprpcd";
    cdsp1 = "cdsp1rpcd";
    gdsp0 = "gdsp0rpcd";
    gdsp1 = "gdsp1rpcd";
    sdsp = "sdsprpcd";
  };

  daemonDevices = domain: [
    "/dev/fastrpc-${domain}"
    "/dev/fastrpc-${domain}-secure"
  ];
  deviceUnits =
    domain: map (device: "${utils.escapeSystemdPath device}.device") (daemonDevices domain);

  dtbSelected =
    config.hardware.deviceTree.enable
    && config.hardware.deviceTree.name != null
    && config.hardware.deviceTree.package != null;
  configurationFile =
    if cfg.machineName != null then
      pkgs.writeText "fastrpc.yaml" ''
        machines:
          ${builtins.toJSON cfg.machineName}:
            DSP_LIBRARY_PATH: fastrpc/dsp
      ''
    else if dtbSelected then
      pkgs.runCommand "fastrpc.yaml"
        {
          nativeBuildInputs = [
            pkgs.buildPackages.dtc
            pkgs.buildPackages.python3
          ];
        }
        ''
          MODEL="$(fdtget ${config.hardware.deviceTree.package}/${config.hardware.deviceTree.name} / model)"
          export MODEL
          python3 - > $out <<'EOF'
          import json
          import os

          print("machines:")
          print(f"  {json.dumps(os.environ['MODEL'])}:")
          print("    DSP_LIBRARY_PATH: fastrpc/dsp")
          EOF
        ''
    else
      null;

  dspLibraries =
    if cfg.boardPackage == null then
      null
    else if cfg.extraDspPackages == { } then
      "${cfg.boardPackage}/lib/dsp"
    else
      pkgs.runCommand "fastrpc-dsp-libraries" { } (
        ''
          cp -rL --no-preserve=mode ${cfg.boardPackage}/lib/dsp $out
        ''
        + lib.concatStrings (
          lib.mapAttrsToList (
            domain: packages:
            lib.concatMapStrings (package: ''
              mkdir -p "$out/${domain}"
              cp -rL --no-preserve=mode --update=none-fail \
                "${package}/lib/dsp/${domain}/." "$out/${domain}/"
            '') packages
          ) cfg.extraDspPackages
        )
      );

  rootServices = lib.listToAttrs (
    map (domain: {
      name = rootDaemonUnits.${domain};
      value.wantedBy = deviceUnits domain;
    }) cfg.rootDaemons
  );
in
{
  options.services.fastrpc = {
    enable = lib.mkEnableOption "Qualcomm FastRPC userspace";

    package = lib.mkPackageOption pkgs "fastrpc" { };

    boardPackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      example = lib.literalExpression "pkgs.hexagon-dsp-binaries-asus-ux3607oa";
      description = ''
        Package containing the board's firmware-matched DSP shells and libraries
        under `lib/dsp`, with one subdirectory per DSP domain.
      '';
    };

    extraDspPackages = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.package);
      default = { };
      apply = lib.mapAttrs (_: lib.unique);
      example = lib.literalExpression ''
        {
          cdsp = [ pkgs.qairt ];
        }
      '';
      description = ''
        Application DSP packages registered by domain. Each package provides its
        libraries under `lib/dsp/<domain>`; the module merges them into the
        YAML-selected board directory without setting global search paths.
      '';
    };

    machineName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "ASUS Zenbook A16 (UX3607OA)";
      description = ''
        Device-tree model used for the FastRPC YAML machine entry. By default,
        the model is read from the DTB selected by `hardware.deviceTree`.
        Set this only when no explicit DTB is selected.
      '';
    };

    rootDaemons = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (lib.attrNames rootDaemonUnits));
      default = [ ];
      apply = lib.unique;
      example = [ "cdsp" ];
      description = ''
        DSP domains whose root/static-PD listeners should start when their
        device nodes appear. Dynamic user-PD clients do not require these
        listeners.
      '';
    };

    audioPd.enable = lib.mkEnableOption ''
      the ADSP Audio PD listener. Enable only with the required DSP payload,
      audio modules, and reserved FastRPC remote heap
    '';

    sensorsPd.enable = lib.mkEnableOption ''
      the ADSP Sensors PD listener. Enable only after installing and
      initializing the board's sensor configuration and registry
    '';
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.boardPackage != null;
        message = "services.fastrpc.boardPackage must be set when FastRPC is enabled.";
      }
      {
        assertion = configurationFile != null;
        message = ''
          FastRPC needs either hardware.deviceTree.enable with an explicit
          hardware.deviceTree.name, or services.fastrpc.machineName.
        '';
      }
    ];

    users.groups.fastrpc = { };

    services.udev.packages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    environment.systemPackages = [ cfg.package ];
    environment.etc = lib.mkMerge [
      (lib.mkIf (configurationFile != null) {
        "qcom/conf.d/fastrpc.yaml" = {
          source = configurationFile;
          mode = "0444";
        };
      })
      (lib.mkIf (dspLibraries != null) {
        "qcom/fastrpc/dsp".source = dspLibraries;
      })
    ];

    systemd.services =
      rootServices
      // lib.optionalAttrs cfg.audioPd.enable {
        adsprpcd_audiopd.wantedBy = deviceUnits "adsp";
      }
      // lib.optionalAttrs cfg.sensorsPd.enable {
        adsprpcd_sensorspd = {
          description = "FastRPC ADSP Sensors PD listener";
          wantedBy = deviceUnits "adsp";
          after = deviceUnits "adsp";
          unitConfig.ConditionPathExists = map (device: "|${device}") (daemonDevices "adsp");
          serviceConfig = {
            Type = "exec";
            ExecStart = "${lib.getExe' cfg.package "adsprpcd"} sensorspd adsp";
            Restart = "on-failure";
            RestartSec = 5;
            RestartForceExitStatus = "SIGTERM";
            RestartPreventExitStatus = "2 32";
          };
        };
      };
  };
}
