{
  den.aspects.security = {
    nixos.security = {
      sudo.enable = false;
      run0 = {
        enable = true;
        persistentAuth.enable = true;
        sudo-shim.enable = true;
      };
    };
  };
}
