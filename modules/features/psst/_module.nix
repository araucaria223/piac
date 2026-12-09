{
  config,
  wlib,
  pkgs,
  lib,
  ...
}:
{
  config.meta.platforms = lib.platforms.linux;
  imports = [ wlib.modules.default ];

  options = {
    colors = lib.mkOption {
      default = { };
      type = lib.types.submodule {
        freeformType = wlib.types.attrsRecursive;
      };
    };

    allowAny = lib.mkEnableOption {
      default = false;
    };
  };

  config = {
    package = lib.mkDefault (pkgs.callPackage ./_package.nix { });
    wrapperFunction = wlib.makeWrapper.wrapVariants;

    wrapperVariants =
      let
        themeDir = "${placeholder config.outputName}";
        env = {
          XDG_CONFIG_HOME = lib.mkIf (config.colors != { }) themeDir;
          PSST_ALLOW_ANY_CALLER = lib.mkIf (config.allowAny) "1";
        };
      in
      {
        keyring = {
          exePath = "bin/psst-keyring-prompter";
          binName = "psst-keyring-prompter";

          inherit env;
        };

        pinentry = {
          exePath = "bin/psst-pinentry";
          binName = "psst-pinentry";

          inherit env;
        };

        polkit = {
          exePath = "bin/psst-polkit-agent";
          binName = "psst-polkit-agent";

          inherit env;
        };
      };

    constructFiles = {
      theme = lib.mkIf (config.colors != { }) {
        key = "psstThemeKdl";
        relPath = lib.mkOverride 0 "psst/theme.kdl";
        content = wlib.generators.toKdl (_: {
          version = 1;
          content = [ config.colors ];
        });
      };
    };
  };
}
