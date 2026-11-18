# Shared Calibre library: LazyLibrarian imports books; Calibre-Web serves them.
{ config, ... }:
let
  serviceContainers = config.flake.modules.nixos.service-containers;
in
{
  flake.modules.nixos.ebook-library =
    {
      config,
      pkgs,
      ...
    }:
    let
      stateDir = "/var/lib/services/ebook-library";
      booksDir = "${stateDir}/books";
      containerService = {
        requires = [
          "podman-network-services.service"
          "ebook-library-init.service"
        ];
        after = [
          "podman-network-services.service"
          "ebook-library-init.service"
        ];
        unitConfig.RequiresMountsFor = [ stateDir ];
      };
      containerEnvironment = {
        PUID = "2000";
        PGID = "2000";
        TZ = config.time.timeZone;
        UMASK = "007";
        DOCKER_MODS = "linuxserver/mods:universal-calibre";
      };
    in
    {
      imports = [ serviceContainers ];

      # Both images drop privileges to this identity, including for shared files.
      users.groups.ebooks.gid = 2000;
      users.users.ebooks = {
        isSystemUser = true;
        uid = 2000;
        group = "ebooks";
        home = stateDir;
      };
      users.users.hutch.extraGroups = [ "ebooks" ];

      systemd.tmpfiles.rules = [
        "d ${stateDir} 0750 ebooks ebooks -"
        "d ${stateDir}/lazylibrarian 0700 ebooks ebooks -"
        "d ${stateDir}/calibre-web 0700 ebooks ebooks -"
        "d ${stateDir}/downloads 2770 ebooks ebooks -"
        "d ${booksDir} 2770 ebooks ebooks -"
      ];

      # Calibre-Web requires a real metadata.db, even for an empty library.
      # Use Calibre to create its schema and preserve any existing library.
      systemd.services.ebook-library-init = {
        description = "Initialize the shared Calibre library";
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.RequiresMountsFor = [ stateDir ];
        environment = {
          HOME = stateDir;
          CALIBRE_CONFIG_DIRECTORY = "${stateDir}/calibre-config";
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "ebooks";
          Group = "ebooks";
          UMask = "0007";
        };
        script = ''
          if [ ! -e ${booksDir}/metadata.db ]; then
            ${pkgs.calibre}/bin/calibredb list --with-library ${booksDir} > /dev/null
          fi
        '';
      };

      virtualisation.oci-containers.containers = {
        lazylibrarian = {
          image = "lscr.io/linuxserver/lazylibrarian:latest";
          environment = containerEnvironment;
          volumes = [
            "${stateDir}/lazylibrarian:/config"
            "${stateDir}/downloads:/downloads"
            "${booksDir}:/books"
          ];
          ports = [ "127.0.0.1:5299:5299" ];
          networks = [ "services" ];
        };
        calibre-web = {
          image = "lscr.io/linuxserver/calibre-web:latest";
          environment = containerEnvironment;
          volumes = [
            "${stateDir}/calibre-web:/config"
            "${booksDir}:/books"
          ];
          ports = [ "127.0.0.1:8083:8083" ];
          networks = [ "services" ];
        };
      };

      systemd.services.podman-lazylibrarian = containerService;
      systemd.services.podman-calibre-web = containerService;
    };
}
