{
  den.aspects.power = {
    nixos.services = {
      upower.enable = true;
      power-profiles-daemon.enable = true;
    };

    persist.system.directories = [
      "/var/lib/upower"
      "/var/lib/power-profiles-daemon"
    ];
  };
}
