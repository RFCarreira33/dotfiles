{ ... }: {
  flake.nixosModules.dashboard = { pkgs, lib, ... }: {
    services.glances.enable = true;

    services.homepage-dashboard = {
      enable = true;
      openFirewall = true;
      allowedHosts = "*";

      settings = {
        layout = [
          {
            Glances = {
              header = false;
              style = "row";
              columns = 4;
            };
          }
          {
            Services = {
              header = true;
              style = "row";
              columns = 2;
            };
          }
        ];
        headerStyle = "clean";
        statusStyle = "dot";
        hideVersion = "true";
      };

      services =
        let
          internalHost = "localhost";
          externalHost = "192.168.1.70";

          mkService = port: {
            inherit port;
            url = "http://${internalHost}:${toString port}";
            href = "http://${externalHost}:${toString port}";
          };

          glances = mkService 61208;
          immich = mkService 2283;
          stremio = mkService 11470;
          adguard = mkService 3003;
        in
        [
          {
            "Glances" = [
              {
                Info.widget = {
                  type = "glances";
                  url = glances.url;
                  metric = "info";
                  chart = false;
                  version = 4;
                };
              }
              {
                "CPU Temp".widget = {
                  type = "glances";
                  url = glances.url;
                  metric = "sensor:Package id 0";
                  chart = false;
                  version = 4;
                };
              }
              {
                Processes.widget = {
                  type = "glances";
                  url = glances.url;
                  metric = "process";
                  chart = false;
                  version = 4;
                };
              }
              {
                Network.widget = {
                  type = "glances";
                  url = glances.url;
                  metric = "network:enp2s0";
                  chart = false;
                  version = 4;
                };
              }
            ];
          }
          {
            "Services" = [
              {
                Immich = {
                  icon = "immich.png";
                  inherit (immich) href;
                  siteMonitor = immich.url;
                  description = "Media Storage";
                };
              }
              {
                Stremio = {
                  icon = "stremio.png";
                  inherit (stremio) href;
                  ping = stremio.href;
                  description = "Streaming but better";
                };
              }
              {
                AdGuard = {
                  icon = "adguard-home.png";
                  inherit (adguard) href;
                  siteMonitor = adguard.url;
                  description = "I hate ads";
                };
              }
            ];
          }
        ];

      customCSS = ''
        body, html {
          font-family: SF Pro Display, Helvetica, Arial, sans-serif !important;
        }
        .font-medium {
          font-weight: 700 !important;
        }
        .font-light {
          font-weight: 500 !important;
        }
        .font-thin {
          font-weight: 400 !important;
        }
        #information-widgets {
          padding-left: 1.5rem;
          padding-right: 1.5rem;
        }
        div#footer {
          display: none;
        }
        .services-group {
          padding-bottom: 3rem;
        };
      '';
    };
  };
}
