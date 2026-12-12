{ ... }: {
  flake.nixosModules.tailscale = { pkgs, lib, ... }: {
    services.tailscale = {
      enable = true;
    };
  };
}
