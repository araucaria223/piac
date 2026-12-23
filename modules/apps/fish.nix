{ den, lib, ... }: {
  den.aspects.shells.fish = den.batteries.wrap {
    name = "fish";

    includes = [
      ({ host, user }: {
        persist.home.directories = [
          ".local/share/fish"
        ];
      })
    ];

    integrations =
      { config, ... }:
      let
        fish = lib.getExe config.wrappers.fish.wrapper;
      in
      {
        foot.settings.main.shell = fish;
        kitty.settings.shell = fish;
      };

    wrapperModule =
      {
        pkgs,
        wlib,
        config,
        lib,
        ...
      }:
      {
        imports = [ wlib.wrapperModules.fish ];

        plugins = with pkgs.fishPlugins; [
          pure
          async-prompt
        ];

        runtimePkgs = [ pkgs.nix-output-monitor ];

        shellAliases = {
          ls = "${lib.getExe pkgs.eza} --icons --follow-symlinks";
          cat = "${lib.getExe pkgs.bat} --theme=base16";
          v = lib.getExe pkgs.neovim;
        };

        abbreviations = {
          d = "cd ~/Downloads";
          infra = "cd ~/Projects/infra";
          lsa = "ls -la";
          lst = "ls --tree";
        };

        configFile.content = with config.theme.paletteNoHash; ''
          fish_vi_key_bindings

          ${lib.getExe pkgs.nix-your-shell} --nom fish | source

          set -g fish_color_normal ${base05}
          set -g fish_color_error ${base08}
          set -g fish_color_command ${base0D}
          set -g fish_color_param ${base0A}
          set -g fish_color_quote ${base0B}
          set -g fish_color_redirection ${base0C}
          set -g fish_color_end ${base09}
          set -g fish_color_operator ${base0E}
          set -g fish_color_escape ${base0E}
          set -g fish_color_autosuggestion ${base03}
          set -g fish_color_comment ${base03}
          set -g fish_color_valid_path --underline
          set -g fish_color_selection --background=${base02} ${base05}
          set -g fish_color_search_match --background=${base02} ${base05}

          set -g fish_pager_color_prefix ${base0D}
          set -g fish_pager_color_completion ${base05}
          set -g fish_pager_color_description ${base03}
          set -g fish_pager_color_progress ${base0C}
          set -g fish_pager_color_secondary ${base04}
        '';
      };
  };
}
