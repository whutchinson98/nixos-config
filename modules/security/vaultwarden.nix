# Bitwarden desktop app and CLI for Vaultwarden
{
  flake.modules.nixos.vaultwarden =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        bitwarden-cli
        bitwarden-desktop
      ];
    };
}
