# Zephyr — Framework 13 AMD laptop
{ inputs, config, ... }:
{
  flake.nixosConfigurations.zephyr = inputs.nixpkgs.lib.nixosSystem {
    modules =
      (with config.flake.modules.nixos; [
        base
        amd
        hutch
        terminal
        dev
        onepassword
        onepassword-ssh
        desktop
        audio
        bluetooth
        tailscale
        podman
        fingerprint
        power
      ])
      ++ [
        inputs.nixos-hardware.nixosModules.framework-13-7040-amd
        ./_hardware.nix
        {
          networking.hostName = "zephyr";
          nixpkgs.hostPlatform = "x86_64-linux";

          services.fwupd.enable = true;

          home-manager.users.hutch.dotfiles = {
            aws.credentialProvider = "onepassword";
            jujutsu.sshSigning.enable = true;
            notificationProxy.startServer = true;
          };

          home-manager.users.hutch.programs.jujutsu.settings.signing.key =
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIENMDh7q29md/cAQWBp13Fk//buN4KiQIiwJze+rRj9P";
        }
      ];
  };
}
