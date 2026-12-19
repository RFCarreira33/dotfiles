{ ... }: {
  flake.nixosModules.samba = { pkgs, lib, ... }: {
    services =
      let
        samba_folder = "/mnt/smb_share/";
      in
      {
        samba = {
          enable = true;
          openFirewall = true;
          settings = {
            global = {
              "server smb encrypt" = "required";
              "server min protocol" = "SMB3_00";
              "workgroup" = "WORKGROUP";
              "security" = "user";
              "hosts allow" = "127.0.0.1 192.168.1.0/24 100.64.0.0/10 localhost";
              "hosts deny" = "ALL";
            };

            smb_share = {
              # TODO: change after we hardware swap
              "path" = samba_folder;
              "create mask" = "0644";
              "directory mask" = "0755";
              "writable" = "yes";
              "browseable" = "yes";
              "guest ok" = "no";
              "valid users" = "rofis";
            };
          };
        };

        samba-wsdd = {
          enable = true;
          openFirewall = true;
        };

        avahi = {
          enable = true;
          publish.enable = true;
          publish.userServices = true;
          openFirewall = true;
        };

        filebrowser = {
          enable = true;
          user = "rofis";
          openFirewall = true;
          settings = {
            root = samba_folder;
          };
        };
      };
  };
}
