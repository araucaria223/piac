{ lib, inputs, ... }: {
  den.aspects.impermanence.btrfs-luks = {
    settings.luksName = lib.mkOption {
      type = lib.types.str;
      default = "crypted";
    };

    settings.device = lib.mkOption {
      type = lib.types.str;
      description = "Block device to partition";
    };

    settings.keepSnapshots = lib.mkOption {
      type = lib.types.int;
      default = 5;
      description = "Number of previous root snapshots to retain";
    };

    settings.swapSize = lib.mkOption {
      type = lib.types.str;
      description = "Swapfile size for hibernation";
    };

    nixos =
      {
        host,
        config,
        lib,
        pkgs,
        ...
      }:
      let
        settings = host.settings.impermanence.btrfs-luks;
        device = "/dev/mapper/${settings.luksName}";
        snapshotPrefix = "root-";
        blankSnapshot = "${snapshotPrefix}blank";
      in
      {
        imports = [ inputs.disko.nixosModules.disko ];

        # Initrd service to swap root for a blank snapshot
        boot.initrd.supportedFilesystems = [ "btrfs" ];

        boot.initrd.systemd.services.rollback-root = lib.mkIf host.settings.impermanence.wipeRootOnBoot {
          description = "Rollback root subvolume to blank snapshot";
          wantedBy = [ "initrd.target" ];
          before = [ "sysroot.mount" ];
          after = [
            "dev-mapper-${settings.luksName}.device"
            "local-fs-pre.target"
          ];
          requires = [ "dev-mapper-${settings.luksName}.device" ];
          unitConfig.DefaultDependencies = "no";
          path = with pkgs; [
            util-linux
            btrfs-progs
            coreutils
          ];
          enableStrictShellChecks = true;
          serviceConfig.Type = "oneshot";
          script = ''
            # bash
                       mkdir -p /mnt
                       cleanup() {
                        umount /mnt 2>/dev/null || true
                       }
                       trap cleanup EXIT

                       mount -t btrfs -o subvol=/ ${lib.escapeShellArg device} /mnt

                       # Guard: blank snapshot must exist
                       if ! btrfs subvolume show /mnt/${blankSnapshot} >/dev/null 2>&1; then
                         echo "rollback: ${blankSnapshot} missing, leaving current root in place" >&2
                         exit 0
                       fi

                       # Guard: only roll back if a root subvolume exists
                       if btrfs subvolume show /mnt/root >/dev/null 2>&1; then
                         timestamp=$(date +%Y%m%d-%H%M%S)
                         target="/mnt/${snapshotPrefix}$timestamp"
                         suffix=0
                         while [ -e "$target" ]; do
                           suffix=$((suffix + 1))
                           target="/mnt/${snapshotPrefix}$timestamp-$suffix"
                         done

                         btrfs subvolume snapshot -r "/mnt/root" "$target"  
                         btrfs subvolume delete -R "/mnt/root"
                       fi
                       
                       btrfs subvolume snapshot /mnt/${blankSnapshot} /mnt/root
          '';
        };

        systemd.services.prune-root-snapshots = {
          description = "Prune old root snapshots";
          path = with pkgs; [
            btrfs-progs
            util-linux
            gnugrep
            coreutils
            gawk
          ];
          serviceConfig.Type = "oneshot";
          enableStrictShellChecks = true;
          script =
            let
              rootDir = "/run/btrfs-root";
            in
            ''
              # bash
                         rootDir="/run/btrfs-root"
                         cleanup() {
                          umount "$rootDir" 2>/dev/null || true
                          rmdir "$rootDir" 2>/dev/null || true
                         }
                         trap cleanup EXIT

                         mkdir -p "$rootDir"
                         mount -t btrfs -o subvol=/ ${lib.escapeShellArg device} "$rootDir"

                         # List snapshots oldest-first, keep newest N, delete rest
                         btrfs subvolume list -o --sort=ogen "$rootDir" \
                         | awk '{print $NF}' \
                         | grep -E '^${snapshotPrefix}[0-9]{8}-[0-9]{6}(-[0-9]+)?$' \
                         | head -n -${toString settings.keepSnapshots} \
                         | while read -r snap; do
                             btrfs property set -ts "$rootDir/$snap" ro false  
                             btrfs subvolume delete "$rootDir/$snap" || true
                           done || true
            '';
        };

        systemd.timers.prune-root-snapshots = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnBootSec = "5min";
            OnUnitActiveSec = "1d";
            Persistent = true;
          };
        };

        # Disk definition
        fileSystems.${host.settings.impermanence.persistRoot}.neededForBoot = true;
        fileSystems."/nix".neededForBoot = true;

        disko.devices.disk.main = {
          type = "disk";
          inherit (settings) device;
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
              name = settings.luksName;
              passwordFile = "${pkgs.writeText "secret" "test"}";
              settings.allowDiscards = true;
              content = {
                type = "btrfs";
                extraArgs = [
                  "-L"
                  "nixos"
                  "-f"
                ];

                postCreateHook = ''
                  # bash
                                   MNTPOINT=$(mktemp -d)
                                   trap 'umount "$MNTPOINT"; rmdir "$MNTPOINT"' EXIT
                                   mount -t btrfs -o subvol=/ /dev/mapper/${settings.luksName} "$MNTPOINT"
                                   btrfs subvolume snapshot -r "$MNTPOINT/root" "$MNTPOINT/${blankSnapshot}"
                                   btrfs property set -ts "$MNTPOINT/${blankSnapshot}" ro true
                '';

                subvolumes =
                  let
                    mountOptions = [
                      "compress=zstd"
                      "discard=async"
                      "noatime"
                    ];
                  in
                  {
                    "/root" = {
                      mountpoint = "/";
                      inherit mountOptions;
                    };

                    "/${baseNameOf host.settings.impermanence.persistRoot}" = {
                      mountpoint = host.settings.impermanence.persistRoot;
                      inherit mountOptions;
                    };

                    "/nix" = {
                      mountpoint = "/nix";
                      inherit mountOptions;
                    };

                    "/swap" = {
                      mountpoint = "/.swapvol";
                      swap.swapfile.size = settings.swapSize;
                    };
                  };
              };
            };
          };
        };
      };
  };
}
