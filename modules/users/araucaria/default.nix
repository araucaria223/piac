{ den, lib, ... }: {
  den.aspects.araucaria = { user }: {
    includes = [
      den.batteries.host-aspects
      den.batteries.primary-user
    ];

    provides.to-hosts.nixos = {
      users.users.${user.userName}.hashedPasswordFile = "/persist/secrets/araucaria-password";
      virtualisation.vmVariantWithDisko = {
        users.users.${user.userName} = {
          hashedPasswordFile = lib.mkForce null;
          password = "password";
        };
      };
    };
  };
}
