{
  den.aspects.fwupd = {
    nixos.services.fwupd.enable = true;

    persist.system.directories = [
      "/var/lib/fwupd"
    ];
  };
}
