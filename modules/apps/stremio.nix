{ den, lib, ... }: {
  den.aspects.media.stremio = den.batteries.wrap {
    name = "stremio";
    integrations = { config, ... }: {
      wlr-which-key.media = [
        {
          key = "s";
          desc = "Stremio";
          cmd = lib.getExe config.wrappers.stremio.wrapper;
        }
      ];
    };

    wrapperModule = { wlib, pkgs, ... }: {
      imports = [ wlib.modules.default ];
      package = pkgs.stremio-service;
    };

    # hacky and bad bubblewrap
    sandbox =
      {
        sloth,
        npmod,
        pkgs,
        ...
      }:
      let
        portal-xdg-open = pkgs.writeShellScriptBin "xdg-open" ''
          exec ${pkgs.glib.bin}/bin/gdbus call --session \
            --dest org.freedesktop.portal.Desktop \
            --object-path /org/freedesktop/portal/desktop \
            --method org.freedesktop.portal.OpenURI.OpenURI \
            "" "$1" "{}"
        '';
      in
      {
        imports = [
          npmod.gui-base
          npmod.network
        ];

        flatpak = {
          appId = "com.stremio.Service";
          desktopFile = "com.stremio.service.desktop";
        };

        gpu.provider = lib.mkForce "nixos";

        timeZone = {
          enable = true;
          provider = "host";
        };

        dbus.policies = {
          "org.kde.StatusNotifierWatcher" = "talk";
        };

        bubblewrap = {
          extraStorePaths = [ portal-xdg-open ];
          sockets.pulse = lib.mkForce false;

          env.PATH = sloth.concat [
            "${portal-xdg-open}/bin:"
            (sloth.envOr "PATH" "/var/empty")
          ];

          bind.rw = lib.mkBefore [
            (sloth.mkdir (sloth.concat' sloth.runtimeDir "/stremio-service"))
            [
              (sloth.mkdir sloth.appCacheDir)
              sloth.xdgCacheHome
            ]
            [
              (sloth.mkdir (sloth.concat' sloth.appDataDir "/stremio-server"))
              (sloth.concat' sloth.homeDir "/.stremio-server")
            ]
          ];
        };
      };

    includes = [
      (den.batteries.unfree [
        "stremio-server"
        "stremio-service"
      ])

      ({ host, user }: {
        persist.home.directories = [
          ".stremio-server"
          ".local/share/stremio"
        ];
      })
    ];
  };
}
