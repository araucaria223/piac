{ den, ... }: {
  den.aspects.stremio.includes = [
    (den.batteries.unfree [
      "stremio-server"
      "stremio-service"
    ])

    ({ host, user }: {
      user = { pkgs, ... }: {
        packages = [ pkgs.stremio-service ];
      };

      persistHome.directories = [
        ".stremio-server"
        ".local/share/stremio"
      ];
    })
  ];
}
