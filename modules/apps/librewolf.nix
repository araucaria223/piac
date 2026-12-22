{ den, inputs, ... }: {
  den.aspects.librewolf = den.batteries.wrap {
    name = "librewolf";

    wrapperModule =
      {
        config,
        wlib,
        pkgs,
        ...
      }:
      {
        imports = [ wlib.modules.default ];

        constructFiles.userChrome = {
          relPath = "chrome/userChrome.css";
          content = ''
            * { border-radius: 0px !important; }

            @-moz-document url("chrome://browser/content/browser.xhtml") {
              /* hide header tab bar */
              #TabsToolbar {
                visibility: collapse !important;
              }

              /* hide sidebar header */
              #sidebar-header,
              #search-box {
                display: none !important;
              }

              /* minimize sidebar splitter */
              #sidebar-splitter {
                background-color: black !important;
                width: 1px !important;
                border: 0px !important;
              }
            }
          '';
        };

        package = pkgs.librewolf.override {
          extraPolicies = {
            ExtensionSettings =
              let
                addons = with inputs.firefox-addons.packages.x86_64-linux; [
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

            Preferences = {
              "toolkit.legacyUserProfileCustomizations.stylesheets" = {
                Value = true;
                Status = "locked";
              };
            };
          };

          extraPrefs = ''
            try {
              const sss = Components.classes["@mozilla.org/content/style-sheet-service;1"]
                .getService(Components.interfaces.nsIStyleSheetService);
              const uri = Services.io.newURI("file://${config.constructFiles.userChrome.path}", null, null);
              if (!sss.sheetRegistered(uri, sss.USER_SHEET)) {
                sss.loadAndRegisterSheet(uri, sss.USER_SHEET);
              }
            } catch (e) {
              Components.utils.reportError(e);
            }
          '';
        };
      };
  };
}
