{
  den.aspects.wireless = {
    nixos.networking.networkmanager = {
      enable = true;
      wifi.powersave = true;
    };

    persist.directories = [
      "/etc/NetworkManager/system-connections"
    ];
  };
}
