{
  den.aspects.wireless = {
    nixos.networking.networkmanager = {
      enable = true;
      wifi.powersave = true;
    };

    persist.system.directories = [
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"

      # Possibly move to new laptop aspect
      "/var/lib/systemd/rfkill"
    ];
  };
}
