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
      nixos =
        {
          host,
          config,
          whichkey,
          ...
        }:
        {
          imports = map (
            menuName:
            inputs.wrappers.lib.getInstallModule {
              name = "wlr-which-key-${menuName}";
              value = [
                {
                  config.settings.menu = lib.concatMap (e: e.${menuName} or [ ]) whichkey;

                  options.theme = lib.mkOption {
                    default = den.batteries.theme host.settings.theme.slug;
                  };
                }

                wrapperModule
              ];
            }
          ) (lib.concatMap builtins.attrNames whichkey |> lib.unique);
        };
    };
}
