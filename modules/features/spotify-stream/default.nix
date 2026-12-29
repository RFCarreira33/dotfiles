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

    services.icecast = {
      enable = true;
      hostname = "localhost";

      admin = {
        user = "admin";
        password = "admin";
      };

      listen = {
        address = "0.0.0.0";
        port = 8000;
      };

      extraConfig = ''
        <authentication>
          <source-password>spotify-local-stream</source-password>
        </authentication>

        <limits>
          <clients>5</clients>
          <sources>1</sources>
        </limits>

        <mount>
          <mount-name>/spotify.mp3</mount-name>
          <max-listeners>5</max-listeners>
        </mount>
      '';
    };

    networking.firewall.allowedTCPPorts = [ 8000 ];

    systemd.user.services = {
      spotify-stream = {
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

      spotify-stream-icecast = {
        description = "Spotify Audio Stream to Icecast";

        wantedBy = [ "default.target" ];
        after = [ "spotify-stream.service" ];

        serviceConfig = {
          Type = "simple";

          ExecStartPre = pkgs.writeShellScript "wait-for-spotify-sink" ''
            for i in $(seq 1 30); do
              if ${pkgs.pulseaudio}/bin/pactl list short sources |
                 ${pkgs.gnugrep}/bin/grep -q 'spotify_sink.monitor'; then
                exit 0
              fi
              sleep 1
            done

            echo "Spotify monitor source not found"
            exit 1
          '';

          ExecStart = ''
            ${pkgs.ffmpeg}/bin/ffmpeg \
              -hide_banner \
              -loglevel warning \
              -f pulse \
              -i spotify_sink.monitor \
              -c:a libmp3lame \
              -b:a 192k \
              -ar 44100 \
              -ac 2 \
              -content_type audio/mpeg \
              -f mp3 \
              icecast://source:spotify-local-stream@127.0.0.1:8000/spotify.mp3
          '';

          Restart = "on-failure";
          RestartSec = 5;
          KillMode = "control-group";
        };
      };
    };
  };
}
