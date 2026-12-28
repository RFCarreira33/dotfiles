{ self, ... }: {
  flake.nixosModules.beldum =
    { config, pkgs, ... }:
    {
      imports = [
        self.nixosModules.server
      ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking.hostName = "beldum";

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-vaapi-driver
          libva-vdpau-driver
          libvdpau-va-gl
        ];
      };

      services = {
        undervolt = {
          enable = true;
          coreOffset = -100;
          gpuOffset = -50;
        };
      };
    };
}
