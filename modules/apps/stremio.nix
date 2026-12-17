{ den, lib, ... }: {
  den.aspects.media.stremio = {
    integrations = { pkgs, ... }: {
      wlr-which-key.media = [
        {
          key = "s";
          desc = "Stremio";
          cmd = lib.getExe pkgs.stremio-service;
        }
      ];
    };

    includes = [
      (den.batteries.unfree [
        "stremio-server"
        "stremio-service"
      ])

      ({ host, user }: {
        user = { pkgs, ... }: {
          packages = [ pkgs.stremio-service ];
        };

        persist.home.directories = [
          ".stremio-server"
          ".local/share/stremio"
        ];
      })
    ];
  };
}
