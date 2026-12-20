{ den, lib, ... }: {
  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      impermanence.btrfs-luks.device = "/dev/vda";
      impermanence.wipeRootOnBoot = true;
      theme.slug = "everforest";
    };
  };

  den.aspects.lookfar = {
    includes = with den.aspects; [
      impermanence

      security
      desktop

      wireless
      bluetooth
      fingerprint
      nh
      direnv
      fetchit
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
