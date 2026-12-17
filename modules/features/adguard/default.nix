{ ... }: {
  flake.nixosModules.adguard = { pkgs, lib, ... }: {
    services.resolved.enable = lib.mkForce false;
    services.adguardhome = {
      enable = true;
      openFirewall = true;
    };
  };
}
