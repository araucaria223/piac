{ den, ... }: {
  den.aspects.desktop = {
    includes = with den.aspects; [
      desktop.niri
      desktop.noctalia

      cursors.phinger
      fonts.jetbrains-mono

      shells.fish
      terminals.foot
      terminals.kitty

      services.psst

      editors.obsidian
      media.stremio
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
