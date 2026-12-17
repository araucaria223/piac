{
  den,
  inputs,
  lib,
  ...
}:
{
  den.quirks.whichkey.description = "wlr-which-key menu entries";

  den.aspects.desktop.wlr-which-key =
    let
      wrapperModule = { wlib, config, ... }: {
        imports = [ wlib.wrapperModules.wlr-which-key ];

        settings = with config.theme; {
          background = palette.base00;
          color = palette.base06;
          border = palette.base0F;

          separator = " ➜ ";
          border_width = 2;
          corner_r = 15;
          padding = 15;
          rows_per_column = 5;
          column_padding = 25;

          anchor = "bottom-right";
          margin_right = 0;
          margin_bottom = 5;
          margin_left = 5;
          margin_top = 0;
        };
      };
    in
    {

      integrations =
        { config, ... }:
        let
          menuWrappers = lib.filterAttrs (n: _: lib.hasPrefix "wlr-which-key-" n) config.wrappers;
        in
        {
          niri = { helpers, ... }: {
            settings.binds = lib.mapAttrs' (
              attrName: wrapper:
              let
                menuName = lib.removePrefix "wlr-which-key-" attrName;
                key = "Mod+Shift+${builtins.substring 0 1 menuName}";
              in
              lib.nameValuePair key (
                helpers.norepeat "Launch ${menuName} which-key menu" {
                  spawn = [ (lib.getExe wrapper.wrapper) ];
                }
              )
            ) menuWrappers;
          };
        };

      nixos =
        {
          host,
          config,
          integrations,
          ...
        }:
        let
          menuFragments = lib.concatMap (e: [ (e.wlr-which-key or { }) ]) integrations;
          menus = lib.zipAttrsWith (_: lib.concatLists) menuFragments;
        in
        {
          imports = map (
            menuName:
            inputs.wrappers.lib.getInstallModule {
              name = "wlr-which-key-${menuName}";
              value = [
                {
                  config.settings.menu = menus.${menuName};

                  options.theme = lib.mkOption {
                    default = den.batteries.theme host.settings.theme.slug;
                  };
                }

                wrapperModule
              ];
            }
          ) (lib.attrNames menus);
        };
    };
}
