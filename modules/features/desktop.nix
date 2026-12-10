{ den, ... }: {
  den.aspects.desktop = {
    includes = [
      den.aspects.obsidian
      den.aspects.kitty

      den.aspects.fish

      den.aspects.niri
      den.aspects.psst

      den.aspects.stremio
    ];

    user = { pkgs, ... }: {
      packages = with pkgs; [
        qbittorrent
        keepassxc
      ];
    };

    nixos = { pkgs, ... }: {
      programs.firefox.enable = true;

      environment.sessionVariables = {
        XDG_DATA_HOME = "$HOME/.local/share";
        XDG_STATE_HOME = "$HOME/.local/state";
        XDG_CONFIG_HOME = "$HOME/.config";
        XDG_CACHE_HOME = "$HOME/.cache";

        XDG_DATA_DIRS = [ "${pkgs.phinger-cursors}/share" ];
        XCURSOR_THEME = "${pkgs.phinger-cursors}/share/icons/phinger-cursors-dark";
        XCURSOR_SIZE = "20";
        XCURSOR_PATH = [ "${pkgs.phinger-cursors}/share/icons" ];

        NIXOS_OZONE_WL = "1";
      };
    };
  };
}
