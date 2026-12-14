{
  den.aspects.cursors.phinger = {
    integrations = { pkgs, ... }: {
      niri.settings = {
        cursor = {
          xcursor-theme = "${pkgs.phinger-cursors}/share/icons/phinger-cursors-dark";
          xcursor-size = 20;
        };

        environment = {
          XDG_DATA_DIRS = [ "${pkgs.phinger-cursors}/share" ];
          XCURSOR_PATH = [ "${pkgs.phinger-cursors}/share/icons" ];
        };
      };
    };
  };
}
