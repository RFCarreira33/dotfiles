{ ... }: {
  flake.nixosModules.dashboard =
    { pkgs, lib, ... }:
    let
      domain = "rfcarreira33.com";

      mkService =
        {
          name,
          port,
          href ? "https://${name}.${domain}",
          ping ? href,
          siteMonitor ? ping,
        }:
        {
          inherit
            name
            port
            href
            ping
            siteMonitor
            ;
          domain = "${name}.${domain}";
        };

      glances = mkService {
        name = "glances";
        port = 61208;
        href = "http://127.0.0.1:61208";
      };

      immich = mkService {
        name = "immich";
        port = 2283;
      };

      stremio = mkService {
        name = "stremio";
        href = "https://web.stremio.com";
        ping = "http://127.0.0.1:11470";
        port = 11470;
      };

      filebrowser = mkService {
        name = "filebrowser";
        port = 8080;
      };

      beszel = mkService {
        name = "beszel";
        port = 8090;
      };

      budget = mkService {
        name = "budget";
        port = 8090;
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
                  url = glances.href;
                  metric = "info";
                  chart = false;
                  version = 4;
                };
              }
              {
                "CPU Temp".widget = {
                  type = "glances";
                  url = glances.href;
                  metric = "sensor:Package id 0";
                  chart = false;
                  version = 4;
                };
              }
              {
                Processes.widget = {
                  type = "glances";
                  url = glances.href;
                  metric = "process";
                  chart = false;
                  version = 4;
                };
              }
              {
                Network.widget = {
                  type = "glances";
                  url = glances.href;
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
                  href = immich.href;
                  siteMonitor = immich.siteMonitor;
                  description = "Media Storage";
                };
              }
              {
                Stremio = {
                  icon = "stremio.png";
                  href = stremio.href;
                  ping = stremio.ping;
                  description = "Streaming but better";
                };
              }
              {
                FileBrowser = {
                  icon = "filebrowser.png";
                  href = filebrowser.href;
                  ping = filebrowser.ping;
                  description = "Samba File Web Manager";
                };
              }
              {
                Beszel = {
                  icon = "beszel.png";
                  href = beszel.href;
                  ping = beszel.ping;
                  description = "System Monitor details";
                };
              }
              {
                ActualBudget = {
                  icon = "actual-budget.png";
                  href = budget.href;
                  ping = budget.ping;
                  description = "Budgeting app";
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
