{ den, lib, ... }: {
  den.aspects.qbittorrent = den.batteries.wrap {
    name = "qbittorrent";

    includes = [
      ({ host, user }: {
        persist.home.directories = [
          ".var/app/org.qbittorrent.qBittorrent/config/qBittorrent"
          ".var/app/org.qbittorrent.qBittorrent/data/qBittorrent"
        ];
      })
    ];

    sandbox = { npmod, sloth, ... }: {
      imports = [
        npmod.gui-base
        npmod.network
      ];

      flatpak.appId = "org.qbittorrent.qBittorrent";

      gpu.provider = lib.mkForce "nixos";

      dbus.policies = {
        "org.kde.StatusNotifierWatcher" = "talk";
      };

      bubblewrap = {
        bind.rw = [
          [
            (sloth.mkdir (sloth.concat' sloth.appConfigDir "/qBittorrent"))
            (sloth.concat' sloth.xdgConfigHome "/qBittorrent")
          ]
          [
            (sloth.mkdir (sloth.concat' sloth.appDataDir "/qBittorrent"))
            (sloth.concat' sloth.xdgDataHome "/qBittorrent")
          ]

          (sloth.mkdir sloth.xdgDownloadDir)
        ];

        tmpfs = [ "/tmp" ];
      };
    };
  };
}
