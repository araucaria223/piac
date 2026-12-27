{ den, lib, ... }: {
  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      impermanence.btrfs-luks = {
        device = "/dev/disk/by-id/nvme-WD_BLACK_SN850X_1000GB_224063800121";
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

      input.trackpad
      input.elecom-huge

      driftwm
    ];

    # TODO: identify which settings could be moved to a laptop aspect
    persist.system.directories = [
      "/var/lib/systemd/backlight"
    ];

    nixos = { pkgs, ... }: {
      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      hardware.facter = {
        enable = true;
        reportPath = ./facter.json;
      };

      # TODO: decide where this should go
      services.userborn = {
        enable = true;
        importLegacyState = false;
      };
      users.mutableUsers = false;

      time.timeZone = "Europe/London";
      i18n.defaultLocale = "en_GB.UTF-8";

      virtualisation.vmVariantWithDisko = {
        hardware.graphics.enable = true;
        hardware.facter.enable = lib.mkForce false;

        disko.devices.disk.main = {
          device = lib.mkForce "/dev/vda";
          content.partitions.luks.content = {
            askPassword = lib.mkForce false;
            passwordFile = lib.mkForce "${pkgs.writeText "secret" "test"}";
          };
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
