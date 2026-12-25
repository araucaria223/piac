{ den, lib, ... }: {
  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      impermanence.btrfs-luks = {
        device = "/dev/nvme0n1";
        swapSize = "18G";
      };
      impermanence.wipeRootOnBoot = true;
      theme.slug = "everforest";
    };
  };

  den.aspects.lookfar = {
    includes = with den.aspects; [
      impermanence
      fwupd

      security
      desktop

      wireless
      bluetooth
      fingerprint
      nh
      direnv
      fetchit
    ];

    # TODO: identify which settings could be moved to a laptop aspect
    persist.system.directories = [
      "/var/lib/systemd/backlight"
    ];

    nixos = {
      boot.loader.systemd-boot.enable = true;

      hardware.facter = {
        enable = true;
        reportPath = ./facter.json;
      };

      virtualisation.vmVariantWithDisko = {
        hardware.graphics.enable = true;
        hardware.facter.enable = lib.mkForce false;

        disko.devices.disk.main = {
          device = lib.mkForce "/dev/vda";
          content.partitions.luks.content.passwordFile = lib.mkForce "${pkgs.writeText "secret" "test"}";
        };

        virtualisation = {
          graphics = true;
          qemu.options = [
            "-device virtio-vga-gl"
            "-display gtk,gl=on"
          ];

          fileSystems."/persist".neededForBoot = true;
        };
      };

      system.stateVersion = "26.11";
    };
  };
}
