{ ... }: {
  flake.nixosModules.immich = { pkgs, lib, ... }: {
    services.immich = {
      enable = true;
      port = 2283;
      host = "0.0.0.0";
      openFirewall = true;

      settings.logging = {
        enabled = true;
        level = "warn";
      };
    };
  };
}
