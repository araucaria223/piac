{ inputs, lib, ... }: {
  den.aspects.disk.btrfs-luks = {
    settings.device = lib.mkOption {
      type = lib.types.str;
      description = "Disk for disko";
    };

    nixos = { host, ... }: {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices.disk.main = {
        type = "disk";
        device = host.settings.disk.btrfs-luks.device;
        content.type = "gpt";

        content.partitions.ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        content.partitions.luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "crypted";
            passwordFile = "/tmp/secret.key";
            settings.allowDiscards = true;
            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos"
                "-f"
              ];

              postCreateHook = ''
                MNTPOINT=$(mktmp -d)
                trap 'umount "$MNTPOINT"; rmdir "$MNTPOINT"' EXIT
                mount -t btrfs -o subvol=/ /dev/mapper/crypted "$MNTPOINT"
                btrfs subvolume snapshot -r "$MNTPOINT/root" "$MNTPOINT/root-blank"
              '';

              subvolumes =
                let
                  opts = [
                    "compress=zstd"
                    "discard=async"
                    "noatime"
                  ];
                in
                {
                  "/root" = {
                    mountpoint = "/";
                    mountOptions = opts;
                  };

                  "/persist" = {
                    mountpoint = "/persist";
                    mountOptions = [ "subvol=persist" ] ++ opts;
                  };

                  "/nix" = {
                    mountpoint = "/nix";
                    mountOptions = [ "subvol=nix" ] ++ opts;
                  };

                  "/swap" = {
                    mountpoint = "/.swapvol";
                    swap.swapfile.size = "16G";
                  };
                };
            };
          };
        };
      };

      fileSystems."/persist".neededForBoot = true;
    };
  };
}
