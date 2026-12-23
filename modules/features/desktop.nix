{ den, ... }: {
  den.aspects.desktop = {
    includes = with den.aspects; [
      desktop.niri
      desktop.noctalia
      desktop.wlr-which-key

      plymouth

      cursors.phinger
      fonts.jetbrains-mono

      shells.fish
      terminals.foot
      terminals.kitty
      nnn

      services.psst

      editors.obsidian
      media.stremio
      media.mpv
      luciole
      luciole.file-picker

      librewolf

      ({ host, user }: {
        persist.home.directories = [
          "Documents"
          "Downloads"
          "Projects"
          "Pictures"
          "Videos"
          "Music"
        ];
      })
    ];

    user = { pkgs, ... }: {
      packages = with pkgs; [
        qbittorrent
        keepassxc
      ];
    };

    nixos = {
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
