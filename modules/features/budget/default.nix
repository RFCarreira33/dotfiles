{ ... }: {
  flake.nixosModules.actual-budget = { pkgs, lib, ... }: {
    services.actual = {
      enable = true;
      settings.port = 8091;
      openFirewall = true;
    };
  };
}
