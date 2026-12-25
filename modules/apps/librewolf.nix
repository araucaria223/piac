{ den, inputs, ... }: {
  den.aspects.librewolf = den.batteries.wrap {
    name = "librewolf";

    includes = [
      ({ host, user }: {
        persist.home.directories = [
          ".config/librewolf"
        ];
      })
    ];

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
