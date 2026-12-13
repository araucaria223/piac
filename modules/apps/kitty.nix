{ den, ... }: {
  den.aspects.kitty = den.batteries.wrap {
    name = "kitty";

    wrapperModule =
      {
        pkgs,
        wlib,
        config,
        lib,
        ...
      }:
      {
        imports = [ wlib.wrapperModules.kitty ];

        env."FONTCONFIG_FILE" =
          let
            customFontconfig = pkgs.makeFontsConf {
              fontDirectories = [ "${pkgs.nerd-fonts.jetbrains-mono}" ];
            };
          in
          "${customFontconfig}";

        settings = with config.theme.palette; {
          scrollback_lines = 10000;
          enable_audio_bell = false;
          disable_ligatures = "never";

          window_padding_width = 10;
          confirm_os_window_close = 0;

          font_family = "JetBrainsMono Nerd Font";

          background = base00;
          foreground = base07;

          cursor = base07;

          selection_foreground = base02;
          selection_background = base01;

          active_tab_foreground = base0B;
          active_tab_background = base03;
          inactive_tab_background = base01;

          color0 = base00;
          color8 = base02;
          color1 = base08;
          color9 = base08;
          color2 = base0B;
          color10 = base0B;
          color3 = base0A;
          color11 = base0A;
          color4 = base0D;
          color12 = base0D;
          color5 = base0E;
          color13 = base0E;
          color6 = base0C;
          color14 = base0C;
          color7 = base03;
          color15 = base03;
        };
      };
  };
}
