{ den, lib, ... }: {
  den.aspects.luciole = den.batteries.wrap {
    name = "luciole";

    file-picker.nixos = { config, ... }: {
      xdg.portal = {
        enable = true;
        extraPortals = [
          config.wrappers.luciole.wrapper
        ];
        config.common."org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
      };
    };

    integrations = { config, ... }: {
      niri.settings.window-rules = [
        {
          matches = [
            { app-id = "dev.noctalia.luciole"; }
          ];
          open-floating = true;
          default-column-width.fixed = 1080;
          default-window-height.fixed = 920;
        }
      ];

      wlr-which-key.tools = [
        {
          key = "l";
          desc = "Luciole";
          cmd = lib.getExe config.wrappers.luciole.wrapper;
        }
      ];
    };

    wrapperModule = { config, ... }: {
      imports = [ ./_module.nix ];

      settings = {
        schema_version = 1;

        browser = {
          view_mode = "list";
          density = "compact";
          show_hidden = true;
          show_preview = true;
          preview_width = 320;
          activation_mode = "double_click";
          typing_mode = "search";
          drop_action = "menu";
          browse_archives = true;
          switch_to_new_tab = true;
          confirm_permanent_deletion = true;
          confirm_drive_removal = true;
          restore_last_window = false;
          single_window = false;
          compact_menus = true;
          context_menu_icons = true;
          show_close_buttons = true;
          show_folder_in_title = true;
          background_opacity = 1.0;
          corner_radius_scale = 1.0;
          sort_by = "name";
          group_by = "none";
          directories_first = true;
          hidden_last = false;
        };
      };

      colors.colors = with config.theme.palette; {
        primary = base0D;
        on_primary = base00;
        primary_container = base0D;
        on_primary_container = base07;

        secondary = base0E;
        on_secondary = base00;
        secondary_container = base0E;
        on_secondary_container = base07;

        tertiary = base0F;
        on_tertiary = base00;
        tertiary_container = base0F;
        on_tertiary_container = base07;

        error = base08;
        on_error = base00;
        error_container = base08;
        on_error_container = base07;

        surface = base00;
        surface_container_low = base01;
        surface_container = base02;
        surface_container_high = base02;
        surface_container_highest = base03;
        on_surface = base05;
        on_surface_variant = base04;

        outline_variant = base03;
        hover = base0E;
        on_hover = base07;
        shadow = base00;
        scrim = base00;
      };
    };
  };
}
