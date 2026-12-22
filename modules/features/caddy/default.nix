{ ... }: {
  flake.nixosModules.caddy =
    { pkgs, ... }:
    let
      default_email = "rodrigocarreira33@gmail.com";
      domain = "rfcarreira33.com";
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

        virtualHosts."home.${domain}".extraConfig = ''
          reverse_proxy 127.0.0.1:8082
        '';
        virtualHosts."stremio.${domain}".extraConfig = ''
          reverse_proxy 127.0.0.1:11470
        '';
        virtualHosts."immich.${domain}".extraConfig = ''
          reverse_proxy 127.0.0.1:2283
        '';
        virtualHosts."filebrowser.${domain}".extraConfig = ''
          reverse_proxy 127.0.0.1:8080
        '';
        virtualHosts."beszel.${domain}".extraConfig = ''
          reverse_proxy 127.0.0.1:8090
        '';
      };

      systemd.services.caddy.serviceConfig.EnvironmentFile = [
        "/etc/secrets/caddy-cloudflare.env"
      ];

      networking.firewall.interfaces."tailscale0".allowedTCPPorts = [
        443
      ];
    };
}
