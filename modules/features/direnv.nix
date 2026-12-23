{ lib, ... }: {
  den.aspects.direnv = {
    includes = [
      ({ host, user }: {
        persist.home.direcotries = [
          ".local/share/direnv"
        ];
      })
    ];

    integrations = { pkgs, ... }: {
      fish.configFile.content = ''
        ${lib.getExe pkgs.direnv} hook fish | source
      '';
    };

    nixos.programs.direnv.enable = true;
  };
}
