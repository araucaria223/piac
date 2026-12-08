{ den, ... }: {
  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      disk.btrfs-luks.device = "/dev/nvme0n1";
      impermanence.wipeRootOnBoot = true;
      theme.slug = "nord";
    };
  };

  den.aspects.lookfar = {
    includes = [
      den.aspects.impermanence
      den.aspects.disk.btrfs-luks

      den.aspects.security
      den.aspects.desktop

      den.aspects.wireless
    ];

    nixos = { pkgs, ... }: {
      boot.loader.grub.enable = false;

      system.stateVersion = "27.05";
    };
  };
}
