{ den, lib, ... }: {
  den.aspects.host-defaults = { host }: {
    nixos.networking.hostName = lib.mkDefault host.name;
  };

  den.schema.host.includes = [ den.aspects.host-defaults ];
}
