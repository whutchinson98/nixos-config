{
  flake.modules.nixos.services =
    { config, pkgs, ... }:
    let
      tlsConfig = ''
        tls {
          dns cloudflare {env.CF_API_TOKEN}
          resolvers 1.1.1.1
        }
      '';
    in
    {
      services.caddy = {
        enable = true;
        package = pkgs.caddy.withPlugins {
          plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
          hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
        };

        environmentFile = config.sops.templates."caddy-env".path;
        openFirewall = false;

        globalConfig = ''
          auto_https disable_redirects
          servers {
            protocols h1 h2
          }
        '';

        virtualHosts = {
          "forge.thehutchery.com".extraConfig = ''
            ${tlsConfig}
            respond "Forge HTTPS is ready."
          '';

          # Replace this response with a loopback upstream when the vault is deployed.
          "vault.thehutchery.com".extraConfig = ''
            ${tlsConfig}
            respond 503
          '';
        };
      };

      sops.secrets.cloudflare_api_token.sopsFile = ../secrets/forge.yaml;
      sops.templates."caddy-env" = {
        content = ''
          CF_API_TOKEN=${config.sops.placeholder.cloudflare_api_token}
        '';
        restartUnits = [ "caddy.service" ];
      };

      networking.firewall = {
        enable = true;
        interfaces.tailscale0.allowedTCPPorts = [ 443 ];
      };
    };
}
