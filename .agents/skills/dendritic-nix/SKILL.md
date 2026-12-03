---
name: dendritic-nix
description: Add, modify, or migrate aspect-oriented Nix configuration with flake-parts. Use for this repo's modules and services, or for composing a feature across NixOS, Home Manager, and nix-darwin.
---

# Dendritic Nix

Organize configuration by aspect, such as SSH or the terminal, so a feature's definitions across NixOS, Home Manager, and nix-darwin can live together. Register each definition under `flake.modules.<class>.<aspect>` and let hosts compose the aspects they need. Use local `let` bindings for values shared by the module definitions in a file.

## Work in this repository

- Follow the repo's [AGENTS.md](../../../AGENTS.md). Inspect a neighboring aspect and the target host before adding a module.
- `flake.nix` auto-loads `modules/` and `services/` with import-tree. Add an aspect under the appropriate tree and keep auto-loaded files as flake-parts modules. Use an underscore-prefixed path component for plain modules that are imported explicitly, such as hardware configuration.
- Keep a feature's NixOS and Home Manager definitions together. Its NixOS module can attach the corresponding Home Manager module to `hutch` via `home-manager.users.hutch.imports`. Multiple files can contribute to the same module name, as in `modules/terminal/`.
- Define shared services under `flake.modules.nixos.services`. Forge composes that module, and `services/containers.nix` owns shared Podman runtime and network configuration.
- When migrating a host-oriented configuration, move reusable feature definitions into aspects and keep host-specific settings in the host module. Evaluate the affected output with `nix eval path:.#...` so new files are included in this Jujutsu working copy.

For standalone flakes, cross-platform aspects, or optional per-module input declarations, see [general dendritic Nix examples](references/examples.md).
