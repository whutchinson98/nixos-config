{
  flake.modules.nixos.services =
    { config, pkgs, ... }:
    let
      stateDirectory = "services/home-assistant";
      dataDir = "/var/lib/${stateDirectory}";

      # Home Assistant migrates the v1 HTTP store into its current format,
      # filling in defaults and trusting Caddy before browser onboarding.
      httpConfig = pkgs.writeText "home-assistant-http.json" (
        builtins.toJSON {
          version = 1;
          minor_version = 1;
          key = "http";
          data = {
            server_host = [ "127.0.0.1" ];
            server_port = 8123;
            trusted_proxies = [ "127.0.0.1/32" ];
            use_x_forwarded_for = true;
          };
        }
      );
    in
    {
      virtualisation.oci-containers.containers.home-assistant = {
        image = "ghcr.io/home-assistant/home-assistant:2026.12.2";
        networks = [ "host" ];
        environment.TZ = config.time.timeZone;
        volumes = [ "${dataDir}:/config" ];
        extraOptions = [ "--stop-timeout=60" ];
      };

      systemd.services.podman-home-assistant = {
        serviceConfig = {
          StateDirectory = stateDirectory;
          StateDirectoryMode = "0700";
        };

        preStart = ''
          if [ ! -e ${dataDir}/.storage/http ]; then
            install -d -m 0700 ${dataDir}/.storage
            install -m 0600 ${httpConfig} ${dataDir}/.storage/http.tmp
            mv -T ${dataDir}/.storage/http.tmp ${dataDir}/.storage/http
          fi
        '';
      };
    };
}
