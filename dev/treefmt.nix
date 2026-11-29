# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
{
  programs.nixfmt.enable = true;
  programs.statix.enable = true;
  programs.nixf-diagnose.enable = true;
  # Vendored third-party code is not ours to format or lint.
  settings.global.excludes = [ "dev/flake-compat.nix" ];
}
