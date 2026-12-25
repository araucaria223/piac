{ den, inputs, ... }: {
  den.aspects.librewolf = den.batteries.wrap {
    name = "librewolf";

    includes = [
      ({ host, user }: {
        persist.home.directories = [
          ".var/app/io.gitlab.librewolf-community/config/librewolf"
          ".var/app/io.gitlab.librewolf-community/data/librewolf"
        ];
      })
    ];

    sandbox =
      {
        sloth,
        npmod,
        pkgs,
        lib,
        ...
      }:
      {
        imports = [
          npmod.gui-base
          npmod.network
        ];

        flatpak.appId = "io.gitlab.librewolf-community";

        gpu.provider = lib.mkForce "nixos";

        dbus.policies = {
          "org.freedesktop.Notifications" = "talk";
          "org.mpris.MediaPlayer2.librewolf" = "own";
          "org.mpris.MediaPlayer2.firefox" = "own";
        };

        bubblewrap = {
          bind.rw = [
            [
              (sloth.mkdir (sloth.concat' sloth.appConfigDir "/librewolf"))
              (sloth.concat' sloth.xdgConfigHome "/librewolf")
            ]

            [
              (sloth.mkdir (sloth.concat' sloth.appDataDir "/librewolf"))
              (sloth.concat' sloth.xdgDataHome "/librewolf")
            ]

            (sloth.mkdir sloth.xdgDownloadDir)
          ];

          tmpfs = [ "/tmp" ];
        };
      };

    wrapperModule =
      {
        config,
        wlib,
        pkgs,
        ...
      }:
      {
        imports = [ wlib.modules.default ];

        package = pkgs.librewolf.override {
          extraPolicies = {
            ExtensionSettings =
              let
                addons = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
                  tridactyl
                  sponsorblock
                  keepassxc-browser
                  sidebery
                ];
              in
              builtins.listToAttrs (
                map (addon: {
                  name = addon.addonId;
                  value = {
                    installation_mode = "force_installed";
                    install_url = "file://${addon}/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${addon.addonId}.xpi";
                  };
                }) addons
              );

            DisableAppUpdate = true;
            ExtensionUpdate = false;
            DisplayBookmarksToolbar = "never";
          };
        };
      };
  };
}
