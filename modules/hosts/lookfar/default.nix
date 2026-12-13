{ den, lib, ... }: {
  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      impermanence.btrfs-luks.device = "/dev/vda";
      impermanence.wipeRootOnBoot = true;
      theme.slug = "nord";
    };
  };

  den.aspects.lookfar = {
    includes = [
      den.aspects.impermanence

      den.aspects.security
      den.aspects.desktop

      den.aspects.wireless
      den.aspects.bluetooth
      den.aspects.fingerprint
      den.aspects.foot
      den.aspects.nh
    ];

    nixos = { pkgs, ... }: {
      boot.loader.grub.enable = false;
      boot.loader.systemd-boot.enable = true;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      virtualisation.vmVariantWithDisko = {
        hardware.graphics.enable = true;
        virtualisation = {
          graphics = true;
          qemu.options = [
            "-device virtio-vga-gl"
            "-display gtk,gl=on"
          ];

          fileSystems."/persist".neededForBoot = true;
        };
      };

      system.stateVersion = "27.05";
    };
  };
}
