{ inputs, den, ... }: {
  den.aspects.desktop.noctalia = den.batteries.wrap {
    name = "noctalia";
    includes = [
      ({ host }: {
        nixos.services = {
          upower.enable = true;
          power-profiles-daemon.enable = true;
          libinput.enable = true;
        };
      })

      ({ host, user }: {
        persist.home = {
          directories = [ ".local/state/noctalia/notification_history_assets" ];
          files = [
            ".local/state/noctalia/notification_history.json"
            ".local/state/noctalia/usage_counts.json"
            ".local/state/noctalia/recently_used.json"
          ];
        };
      })
    ];

    provides = { config, lib, ... }: {
      niri = import ./_niri-integration.nix { inherit config lib; };
    };

    wrapperModule = { wlib, ... }: {
      imports = [
        wlib.wrapperModules.noctalia

        ./_theme.nix
        ./_bar.nix
        ./_session.nix
      ];

      settings = {
        audio.enable_sounds = true;

        backdrop = {
          enabled = true;
          blur_intensity = 0.5;
          tint_intensity = 0.3;
        };

        brightness.minimum_brightness = 0.01;
        control_center = {
          sidebar_section = "none";
          width = 600;
          calendar.show_events_card = false;
        };

        dock.enabled = false;

        location.auto_locate = false;
        nightlight.enabled = true;
        notification.layer = "overlay";

        osd = {
          background_opacity = 0.97;
          offset_x = 10;
          orientation = "vertical";
          position = "center_right";
          position_vertical = "center_right";
        };

        shell = {
          launch_apps_as_systemd_services = false;
          niri_overview_type_to_launch_enabled = true;
          setup_wizard_enabled = false;

          launcher.compact = true;
          screenshot.confirm_region = true;
          panel = {
            clipboard_placement = "attached";
            open_near_click_control_center = true;
          };
        };
      };
    };
  };
}
