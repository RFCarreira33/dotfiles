{ ... }: {
  flake.nixosModules.stremio = { pkgs, lib, ... }: {
    environment.systemPackages = with pkgs; [
      stremio-service
    ];

    networking.firewall = {
      allowedTCPPorts = [
        11470
        12470
      ];
    };

    systemd.user.services.stremio-service = {
      description = "Stremio Service";
      wantedBy = [ "default.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        ExecStart = "${pkgs.xvfb-run}/bin/xvfb-run -a ${pkgs.stremio-service}/bin/stremio-service";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };

    users.users."rofis".linger = true;
  };
}
