{
  flake.modules.nixos.services =
    { config, pkgs, ... }:
    let
      dataDir = "/var/lib/services/vaultwarden";
      secretsDir = "/var/lib/services/vaultwarden-secrets";
      passwordFile = "${secretsDir}/database-password";
      adminTokenFile = "${secretsDir}/admin-token";
      databaseUrlFile = "${secretsDir}/database-url";
      adminHashFile = "${secretsDir}/admin-token-hash";
    in
    {
      systemd.services.vaultwarden-init = {
        description = "Provision the Vaultwarden database and credentials";
        requires = [ "podman-postgresql.service" ];
        after = [ "podman-postgresql.service" ];
        path = [
          config.virtualisation.podman.package
          pkgs.libargon2
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          StateDirectory = [
            "services/vaultwarden"
            "services/vaultwarden-secrets"
          ];
          StateDirectoryMode = "0700";
          UMask = "0077";
        };
        script = ''
          for secret in ${passwordFile} ${adminTokenFile}; do
            if [ ! -e "$secret" ]; then
              openssl rand -hex 32 > "$secret.tmp"
              mv "$secret.tmp" "$secret"
            fi
          done

          # The PostgreSQL container's local socket allows its own postgres user
          # to provision the database without reading the bootstrap password.
          pg_admin() {
            podman exec --interactive --user postgres postgresql \
              psql --no-psqlrc --no-password --quiet --set=ON_ERROR_STOP=1 \
                --username=postgres --dbname=postgres "$@"
          }

          pg_admin <<'SQL'
          SELECT 'CREATE ROLE vaultwarden LOGIN'
            WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'vaultwarden')\gexec
          SELECT 'CREATE DATABASE vaultwarden OWNER vaultwarden'
            WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'vaultwarden')\gexec
          REVOKE CONNECT ON DATABASE vaultwarden FROM PUBLIC;
          SQL

          # psql hashes the password before issuing ALTER ROLE.
          read -r password < ${passwordFile}
          printf '%s\n%s\n' "$password" "$password" | pg_admin --command='\password vaultwarden'
          printf 'postgresql://vaultwarden:%s@postgresql:5432/vaultwarden\n' "$password" > ${databaseUrlFile}.tmp
          mv ${databaseUrlFile}.tmp ${databaseUrlFile}

          salt=$(openssl rand -hex 16)
          read -r adminToken < ${adminTokenFile}
          printf '%s' "$adminToken" | argon2 "$salt" -id -m 16 -t 3 -p 4 -e > ${adminHashFile}.tmp
          mv ${adminHashFile}.tmp ${adminHashFile}
        '';
      };

      virtualisation.oci-containers.containers.vaultwarden = {
        image = "docker.io/vaultwarden/server:1.37.5";
        dependsOn = [ "postgresql" ];
        networks = [ "services" ];
        ports = [ "127.0.0.1:8222:80" ];
        environment = {
          DOMAIN = "https://vault.thehutchery.com";
          DATABASE_URL_FILE = "/run/secrets/database-url";
          ADMIN_TOKEN_FILE = "/run/secrets/admin-token-hash";
          SIGNUPS_ALLOWED = "false";
        };
        volumes = [
          "${dataDir}:/data"
          "${databaseUrlFile}:/run/secrets/database-url:ro"
          "${adminHashFile}:/run/secrets/admin-token-hash:ro"
        ];
      };

      systemd.services.podman-vaultwarden = {
        requires = [ "vaultwarden-init.service" ];
        after = [ "vaultwarden-init.service" ];
        partOf = [ "podman-postgresql.service" ];
      };
    };
}
