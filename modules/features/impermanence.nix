{
  inputs,
  den,
  lib,
  ...
}:
{
  den.quirks = {
    persist.description = "System paths kept on /persist";
    persistHome.description = "Home paths kept on /persist";
  };

  den.aspects.impermanence = {
    includes = [
      den.aspects.impermanence.collect
      den.aspects.impermanence.collect-home
      den.aspects.impermanence.rollback-btrfs
    ];

    settings.wipeRootOnBoot = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Roll the root filesystem back to its empty snapshot on boot";
    };

    nixos = {
      imports = [ inputs.impermanence.nixosModules.impermanence ];

      environment.persistence."/persist" = {
        hideMounts = true;
        files = [
          "/etc/machine-id"
          "/etc/adjtime"
          "/var/lib/systemd/credential.secret"
        ];
        directories = [
          "/var/lib/nixos"
        ];
      };
    };
  };

  den.aspects.impermanence.collect = {
    nixos = { persist, lib, ... }: {
      environment.persistence."/persist" = {
        directories = lib.unique (lib.concatMap (e: e.directories or [ ]) persist);
        files = lib.unique (lib.concatMap (e: e.files or [ ]) persist);
      };
    };
  };

  den.aspects.impermanence.collect-home = { host, user }: {
    nixos = { persistHome, lib, ... }: {
      environment.persistence."/persist".users.${user.userName} = {
        directories = lib.unique (lib.concatMap (e: e.directories or [ ]) persistHome);
        files = lib.unique (lib.concatMap (e: e.files or [ ]) persistHome);
      };
    };
  };

  den.aspects.impermanence.rollback-btrfs.nixos =
    {
      host,
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config =
        lib.mkIf (host.hasAspect den.aspects.disk.btrfs-luks && host.settings.impermanence.wipeRootOnBoot)
          {
            boot.initrd.supportedFilesystems = [ "btrfs" ];
            boot.initrd.systemd.extraBin.btrfs = lib.getExe' pkgs.btrfs-progs "btrfs";
            boot.initrd.systemd.extraBin.date = lib.getExe' pkgs.coreutils "date";

            boot.initrd.systemd.services.rollback-root = {
              description = "Rollback btrfs root subvolume";
              wantedBy = [ "initrd.target" ];
              after = [ "systemd-cryptsetup@crypted.service" ];
              before = [ "sysroot.mount" ];

              unitConfig.DefaultDependencies = "no";
              serviceConfig.Type = "oneshot";
              enableStrictShellChecks = true;

              script = ''
                # bash
                         mkdir -p /mnt
                         mount -t btrfs -o subvol=/ /dev/mapper/crypted /mnt

                         # Preserve outgoing root with timestamp
                         if [ -e /mnt/root ]; then
                           mv /mnt/root "/mnt/root-$(date +%Y%m%d-%H%M%S)"
                         fi

                         # Recreate root from empty snapshot
                         btrfs subvolume snapshot /mnt/root-blank /mnt/root
                         btrfs property set /mnt/root ro false

                         umount /mnt
              '';
            };

            systemd.services.prune-roots = {
              serviceConfig.Type = "oneshot";
              after = [ "dev-mapper-crypted.device" ];
              requires = [ "dev-mapper-crypted.device" ];
              enableStrictShellChecks = true;

              script = ''
                # bash
                         mp=$(mktemp -d); trap 'umount "$mp"; rmdir "$mp"' EXIT
                         mount -t btrfs -o subvol=/ /dev/mapper/crypted "$mp"
                         cutoff=$(date -d '20 days ago' +%Y%m%d%H%M%S)
                         for d in "$mp"/root-????????-??????; do
                           [ -d "$d" ] || continue
                           ts=$(printf '%s' "$d" | sed 's|.*/root-||; s|-||g')
                           [ "$ts" -lt "$cutoff" ] || continue
                           btrfs subvolume list -o "$d" | cut -f9 -d' ' | while read -r s; do
                             btrfs subvolume delete "$mp/$s"
                           done
                           btrfs subvolume delete "$d"
                         done
              '';
            };

            systemd.timers.prune-roots = {
              wantedBy = [ "timers.target" ];
              timerConfig = {
                OnCalendar = "daily";
                Persistent = true;
              };
            };
          };
    };
}
