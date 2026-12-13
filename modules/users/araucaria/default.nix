{ den, ... }: {
  den.aspects.araucaria = { user }: {
    includes = [
      den.batteries.host-aspects
      den.batteries.primary-user
    ];

    provides.to-hosts.nixos.virtualisation.vmVariantWithDisko = {
      users.users.${user.userName}.password = "password";
    };
  };
}
