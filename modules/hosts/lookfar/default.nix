{ den, ... }: {
  den.aspects.lookfar = {
    includes = [
      den.aspects.impermanence
      den.aspects.disk.btrfs-luks

      den.aspects.security

      den.aspects.desktop
    ];

    nixos = { pkgs, ... }: {
      boot.loader.grub.enable = false;
    };
  };
}