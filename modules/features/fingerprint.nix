{
  den.aspects.fingerprint = {
    nixos.services.fprintd.enable = true;

    persist.system.directories = [
      {
        directory = "/var/lib/fprint";
        mode = "0700";
      }
    ];
  };
}
