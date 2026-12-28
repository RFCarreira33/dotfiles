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
        spotify-stream
        # spotify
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

      users.groups.storage = {
        gid = 2000;
      };

      services.udev.extraRules =
        let
          mkRule = as: lib.concatStringsSep ", " as;
          mkRules = rs: lib.concatStringsSep "\n" rs;
        in
        mkRules ([
          (mkRule [
            ''ACTION=="add|change"''
            ''SUBSYSTEM=="block"''
            ''KERNEL=="sd[a-z]"''
            ''ATTR{queue/rotational}=="1"''
            ''RUN+="${pkgs.hdparm}/bin/hdparm -B 90 -S 41 /dev/%k"''
          ])
        ]);

      environment.systemPackages = with pkgs; [
        rsync
      ];

      users.users."rofis".linger = true;
    };
}
