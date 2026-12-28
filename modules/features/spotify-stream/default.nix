{ self, config, ... }: {
  flake.nixosModules.spotify-stream = { pkgs, lib, ... }: {
    imports = with self.nixosModules; [ spotify ];

    environment.systemPackages = with pkgs; [
      spotify
      xvfb
      pulseaudio
      ffmpeg
      # x11vnc
    ];

    systemd.user.services.spotify-stream = {
      description = "Spotify Desktop (Virtual Display)";
      wantedBy = [ "default.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        Type = "simple";

        ExecStartPre = pkgs.writeShellScript "spotify-stream-prestart" ''
          # Clean up stale Spotify processes
          ${pkgs.procps}/bin/pkill -u rofis -x spotify || true

          ${pkgs.pulseaudio}/bin/pulseaudio \
            --start \
            --exit-idle-time=-1 \
            --load=module-native-protocol-unix

          sleep 2

          if ! ${pkgs.pulseaudio}/bin/pactl list short sinks |
               ${pkgs.gnugrep}/bin/grep -q 'spotify_sink'; then
            ${pkgs.pulseaudio}/bin/pactl load-module \
              module-null-sink sink_name=spotify_sink
          fi

          ${pkgs.pulseaudio}/bin/pactl set-default-sink spotify_sink
        '';

        # -s "-screen 0 1920x1080x24" \
        ExecStart = ''
          ${pkgs.xvfb-run}/bin/xvfb-run -a \
            /run/current-system/sw/bin/spotify
        '';

        Restart = "on-failure";
        RestartSec = 5;

        Environment = [
          "PULSE_SINK=spotify_sink"
        ];

        KillMode = "control-group";
      };
    };
  };
}
