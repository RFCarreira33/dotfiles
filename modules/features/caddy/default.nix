{ lib, ... }: {
  flake.nixosModules.caddy =
    { pkgs, ... }:
    let
      default_email = "rodrigocarreira33@gmail.com";
      domain = "rfcarreira33.com";

      services = {
        home = 8082;
        stremio = 11470;
        immich = 2283;
        filebrowser = 8080;
        beszel = 8090;
        budget = 8091;
        spotify = 8000;
      };
    in
    {
      services.caddy = {
        enable = true;

        package = pkgs.caddy.withPlugins {
          plugins = [
            "github.com/caddy-dns/cloudflare@v0.2.4"
          ];
          hash = "sha256-Oirb6ZtU/c6C/SfICWpfBAEGDTepWShPQdWW0LlhF20=";
        };

        globalConfig = ''
          email ${default_email}
          acme_dns cloudflare {env.CLOUDFLARE_DNS_API_TOKEN}
        '';

        virtualHosts = lib.mapAttrs' (
          name: port:
          lib.nameValuePair "${name}.${domain}" {
            extraConfig = ''
              reverse_proxy 127.0.0.1:${toString port}
            '';
          }
        ) services;
      };

      systemd.services.caddy.serviceConfig.EnvironmentFile = [
        "/etc/secrets/caddy-cloudflare.env"
      ];

      networking.firewall.interfaces."tailscale0".allowedTCPPorts = [
        443
      ];
    };
}
