# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
{
  description = "Private development inputs for glymur-hardware";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  # Identity outputs: the point of this flake is its locked inputs, which the
  # root flake loads via ./flake-compat.nix so they stay out of the public
  # input graph (nixos-hardware's privateInputs pattern).
  outputs = inputs: inputs;
}
