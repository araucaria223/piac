{ den, lib, ... }: {
  den.aspects.host-defaults = { host }: {
    nixos = {
      networking.hostName = lib.mkDefault host.name;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  den.schema.host.includes = [
    den.aspects.host-defaults
    den.batteries.mutual-provider
  ];
}
