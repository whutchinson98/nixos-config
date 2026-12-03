# General dendritic Nix examples

## Module Pattern

Each file is a flake-parts module that defines config for multiple configuration classes:

```nix
{ inputs, config, ... }: let
  # Shared values — replaces specialArgs
  sharedPort = 2277;
in {
  flake.modules.nixos.aspect-name = {
    # NixOS system configuration
  };

  flake.modules.darwin.aspect-name = {
    # macOS system configuration
  };

  flake.modules.homeManager.aspect-name = {
    # Home Manager user configuration
  };

  perSystem = { pkgs, ... }: {
    # Per-system packages, devShells, etc.
  };
}
```

## Complete Example: SSH

```nix
# modules/ssh.nix
{ inputs, config, ... }: let
  scpPort = 2277;
in {
  flake.modules.nixos.ssh = {
    services.openssh = {
      enable = true;
      ports = [ scpPort ];
    };
    networking.firewall.allowedTCPPorts = [ scpPort ];
  };

  flake.modules.darwin.ssh = {
    # macOS built-in SSH server config
  };

  flake.modules.homeManager.ssh = {
    # ~/.ssh/config, authorized_keys, etc.
  };

  perSystem = { pkgs, ... }: {
    # Custom packages using SSH facilities
  };
}
```

## User Definition Example

```nix
# modules/vic.nix
let
  userName = "vic";
in {
  flake.modules.nixos.${userName} = {
    users.users.${userName} = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };

  flake.modules.darwin.${userName} = {
    system.primaryUser = userName;
  };

  flake.modules.homeManager.${userName} = { pkgs, lib, ... }: {
    home.username = lib.mkDefault userName;
    home.homeDirectory = lib.mkDefault (
      if pkgs.stdenvNoCC.isDarwin
      then "/Users/${userName}"
      else "/home/${userName}"
    );
    home.stateVersion = lib.mkDefault "25.05";
  };
}
```

## Minimal flake.nix

```nix
{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    # other inputs...
  };
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; }
    (inputs.import-tree ./modules);
}
```

## Dynamic Inputs (Optional)

With `vic/flake-file`, inputs can be declared per-module:

```nix
# modules/home/vim.nix
{ inputs, ... }: {
  flake-file.inputs.nixvim.url = "github:nix-community/nixvim";
  flake.modules.homeManager.vim = {
    # config using inputs.nixvim
  };
}
```

## Related patterns

- `perSystem` defines per-system outputs such as packages and devShells.
- Configuration classes include `nixos`, `darwin`, `homeManager`, and custom classes. Register definitions only for classes the feature uses.
- The pattern can also be applied outside flakes. See [dendritic-unflake](https://github.com/vic/dendritic-unflake) for an example.
