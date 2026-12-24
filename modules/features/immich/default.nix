{ ... }: {
  flake.nixosModules.immich = { pkgs, lib, ... }: {
    users.users.immich.extraGroups = [ "storage" ];
    services.immich = {
      enable = true;
      port = 2283;
      host = "0.0.0.0";
      openFirewall = true;
      mediaLocation = "/mnt/hdd/immich_storage/";

      settings.logging = {
        enabled = true;
        level = "warn";
      };
    };
  };
}
