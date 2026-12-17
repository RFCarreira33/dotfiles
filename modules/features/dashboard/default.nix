{ ... }: {
  flake.nixosModules.dashboard =
    { pkgs, lib, ... }:
    let
      domain = "rfcarreira33.com";

      mkService =
        {
          name,
          port,
          secure ? true,
        }:
        {
          inherit name port secure;
          domain = "${name}.${domain}";
          url = if secure then "https://${name}.${domain}" else "http://127.0.0.1:${toString port}";
        };

      glances = mkService {
        name = "glances";
        port = 61208;
        secure = false;
      };

      immich = mkService {
        name = "immich";
        port = 2283;
      };

      stremio = mkService {
        name = "stremio";
        port = 11470;
      };

      adguard = mkService {
        name = "adguard";
        port = 3003;
      };
    in
    {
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

        services = [
          {
            Glances = [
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
            Services = [
              {
                Immich = {
                  icon = "immich.png";
                  href = immich.url;
                  siteMonitor = immich.url;
                  description = "Media Storage";
                };
              }
              {
                Stremio = {
                  icon = "stremio.png";
                  href = stremio.url;
                  ping = stremio.url;
                  description = "Streaming but better";
                };
              }
              # {
              #   AdGuard = {
              #     icon = "adguard-home.png";
              #     href = adguard.url;
              #     siteMonitor = adguard.url;
              #     description = "I hate ads";
              #   };
              # }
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
          }
        '';
      };
    };
}
