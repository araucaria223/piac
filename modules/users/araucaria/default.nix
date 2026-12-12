{ den, ... }: {
  den.aspects.araucaria = {
    includes = [
      den.batteries.host-aspects
      den.batteries.primary-user
    ];

    user = {
      password = "password";
    };
  };
}
