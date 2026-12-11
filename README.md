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

## Optional video acceleration

Enable the experimental Qualcomm Iris VA-API driver in your NixOS configuration:

```nix
hardware.asus-zenbook-a16.videoAcceleration.enable = true;
```

This registers `qcom-va-driver` with the graphics driver lookup path and enables GStreamer's VA elements. Codec availability depends on the Iris firmware. CDSP video processing is disabled; GPU copy and Vulkan video processing are included.

## Credits

- [FixItFoundry/zenbook-a16-linux](https://github.com/FixItFoundry/zenbook-a16-linux)
- [omacom/omarchy-pkgs](https://github.com/omacom/omarchy-pkgs)
