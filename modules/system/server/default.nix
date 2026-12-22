{ self, ... }: {
  flake.nixosModules.server =
    {
      pkgs,
      lib,
      ...
    }:
    let
      modules = with self.nixosModules; [
        core
        network
        nvim
        tmux
        immich
        tailscale
        dashboard
        stremio
        # adguard
        caddy
        samba
        beszel
        actual-budget
      ];

    in
    {
      imports = modules;

      networking.firewall = {
        enable = true;
        allowedTCPPorts = [
          22
          80
          443
        ];
      };

      services.openssh = {
        enable = true;
        # settings = {
        #   PasswordAuthentication = false;
        #   PermitRootLogin = "no";
        # };
      };

      virtualisation.docker.enable = true;

      system.autoUpgrade = {
        enable = true;
        allowReboot = false;
      };

      services.logind.settings.Login = {
        HandlePowerKey = "ignore";
      };

      nix = {
        gc = lib.mkForce {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 10d";
        };
      };

      environment.systemPackages = with pkgs; [
        rsync
      ];
    };
}
