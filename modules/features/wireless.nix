{
  den.aspects.wireless = {
    nixos.networking.networkmanager = {
      enable = true;
      wifi.powersave = true;
    };

    persist.system.directories = [
      "/etc/NetworkManager/system-connections"
    ];
  };
}
