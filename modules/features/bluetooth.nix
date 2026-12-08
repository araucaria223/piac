{
  den.aspects.bluetooth = {
    nixos.hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    persist.directories = "/var/lib/bluetooth";
  };
}
