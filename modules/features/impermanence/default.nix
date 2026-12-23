{
  den,
  lib,
  inputs,
  ...
}:
{
  den.quirks.persist.description = "Paths kept on the persistent subvolume, consumed by impermanence";

  den.aspects.impermanence = {
    includes = [
      den.aspects.impermanence.collect
      den.aspects.impermanence.btrfs-luks
    ];

    settings.persistRoot = lib.mkOption {
      type = lib.types.str;
      default = "/persist";
      description = "Name of persistent subvolume";
    };

    settings.wipeRootOnBoot = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Roll the root filesystem back to its empty snapshot on boot";
    };

    nixos = { host, ... }: {
      imports = [ inputs.impermanence.nixosModules.impermanence ];

      environment.persistence.${host.settings.impermanence.persistRoot} = {
        hideMounts = true;
        files = [
          "/etc/machine-id"
          "/etc/adjtime"
          "/var/lib/systemd/credential.secret"
        ];
        directories = [
          "/var/lib/nixos"

          "/var/log/journal"
          "/var/lib/systemd/coredump"
        ];
      };
    };
  };
}
