{ den, ... }: {
  den.aspects.desktop = {
    includes = [
      den.aspects.cursors.phinger
      den.aspects.fonts.jetbrains-mono

      den.aspects.obsidian
      den.aspects.kitty

      den.aspects.fish

      den.aspects.niri
      den.aspects.noctalia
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

        NIXOS_OZONE_WL = "1";
      };
    };
  };
}
