{
  den.aspects.fonts.jetbrains-mono = {
    integrations =
      { pkgs, ... }:
      let
        customFontconfig = pkgs.makeFontsConf {
          fontDirectories = [ "${pkgs.nerd-fonts.jetbrains-mono}" ];
        };
      in
      {
        foot = {
          env."FONTCONFIG_FILE" = "${customFontconfig}";
          settings.main.font = "JetBrainsMono Nerd Font:size=11";
        };

        kitty = {
          env."FONTCONFIG_FILE" = "${customFontconfig}";
          settings.font_family = "JetBrainsMono Nerd Font";
        };
      };
  };
}
