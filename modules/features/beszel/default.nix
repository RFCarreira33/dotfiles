{ ... }: {
  flake.nixosModules.beszel = { pkgs, lib, ... }: {
    services.beszel = {
      hub = {
        enable = true;
        port = 8090;
      };

      agent = {
        enable = true;
        openFirewall = true;
        smartmon.enable = true;
        environmentFile = "/etc/secrets/beszel-agent.env";
      };
    };
  };
}
