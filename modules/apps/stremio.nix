{ den, ... }: {
  den.aspects.media.stremio.includes = [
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
}
