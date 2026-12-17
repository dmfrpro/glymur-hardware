<!--
SPDX-FileCopyrightText: 2026 dmfrpro
SPDX-License-Identifier: MIT
-->
# glymur-hardware

NixOS hardware support for the ASUS Zenbook A16 UX3607OA (Snapdragon X2 Elite / Glymur)

## Usage

Add the flake input:

```nix
{
  inputs.glymur-hardware.url = "github:dmfrpro/glymur-hardware";

  outputs = { nixpkgs, glymur-hardware, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      modules = [
        glymur-hardware.nixosModules.zenbook-ux3607oa
        ./configuration.nix
      ];
    };
  };
}
```

## FastRPC

Enable FastRPC and its CDSP root listener:

```nix
{
  services.fastrpc = {
    enable = true;
    rootDaemons = [ "cdsp" ];
  };

  users.users.your-user.extraGroups = [ "fastrpc" ];
}
```

The hardware profile selects the firmware-matched ASUS board package. FastRPC
reads the machine model from the selected device tree and generates its YAML
configuration automatically. Selected listeners start when their DSP devices
appear; dynamic-PD workloads can also use FastRPC directly without them.

## Optional QTEE

Enable the Qualcomm QTEE clients, supplicant, and listeners:

```nix
{
  services.minkipc.enable = true;

  users.users.your-user.extraGroups = [ "qcomtee" ];
}
```

## Optional video acceleration

Enable the experimental Qualcomm Iris VA-API driver in your NixOS configuration:

```nix
hardware.asus-zenbook-a16.videoAcceleration.enable = true;
```

This registers `qcom-va-driver` with the graphics driver lookup path and enables
GStreamer's VA elements. Codec availability depends on the Iris firmware. CDSP,
GPU copy, and Vulkan video processing are included. Enabling video acceleration
also configures the CDSP FastRPC listener with the firmware-matched ASUS payload.

The default `IRIS_VAAPI_VPP=auto` prefers CDSP for geometry and conversion and
Vulkan for overlays. Set `IRIS_VAAPI_VPP=vulkan` to use only Vulkan, or
`IRIS_VAAPI_VPP=cdsp` to require CDSP.

## Credits

- [FixItFoundry/zenbook-a16-linux](https://github.com/FixItFoundry/zenbook-a16-linux)
- [omacom/omarchy-pkgs](https://github.com/omacom/omarchy-pkgs)
- [burk3/glymur-flake](https://github.com/burk3/glymur-flake)
- [code.srx.digital/srx-nixos-hardware](https://code.srx.digital/srx/srx-nixos-hardware)
