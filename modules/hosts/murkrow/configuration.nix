{ self, ... }: {
  flake.nixosModules.murkrow =
    { config, pkgs, ... }:
    {
      imports = [
        self.nixosModules.desktop
        self.nixosModules.i3
      ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking.hostName = "murkrow";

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
          coreOffset = -80;
          gpuOffset = -50;
        };

        libinput = {
          enable = true;
          touchpad.naturalScrolling = true;
        };

        tlp = {
          enable = true;
          settings = {
            PLATFORM_PROFILE_ON_BAT = "balanced";
            CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
            CPU_BOOST_ON_BAT = 1;
            CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
            MEM_SLEEP_ON_BAT = "deep";

            PLATFORM_PROFILE_ON_AC = "performance";
            CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
            CPU_BOOST_ON_AC = 1;
            CPU_SCALING_GOVERNOR_ON_AC = "performance";

            WOL_DISABLE = "Y";
          };
        };
      };
    };
}
