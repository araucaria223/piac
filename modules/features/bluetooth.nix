{
  den.aspects.bluetooth = {
    nixos.hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    persist.system.directories = [ "/var/lib/bluetooth" ];
  };
}
