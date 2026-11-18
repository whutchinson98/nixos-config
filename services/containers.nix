# Shared Podman runtime for the Forge services and the ebook library.
{ config, ... }:
{
  flake.modules.nixos.services.imports = [ config.flake.modules.nixos.service-containers ];

  flake.modules.nixos.service-containers =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.nixos.podman ];

      virtualisation.oci-containers.backend = "podman";

      # Containers opt into this network with networks = [ "services" ].
      # Keep it across service restarts so other containers stay connected.
      systemd.services.podman-network-services = {
        description = "Shared network for personal services";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.podman}/bin/podman network create --ignore services";
        };
      };
    };
}
