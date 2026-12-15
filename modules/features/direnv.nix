{ lib, ... }: {
  den.aspects.direnv = {
    integrations = { pkgs, ... }: {
      fish.configFile.content = ''
        ${lib.getExe pkgs.direnv} hook fish | source
      '';
    };

    nixos.programs.direnv.enable = true;
  };
}
