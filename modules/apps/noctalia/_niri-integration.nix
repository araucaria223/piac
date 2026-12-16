{ config, lib }:
let
  noctalia = lib.getExe config.wrappers.noctalia.wrapper;

  ipc =
    args:
    [
      noctalia
      "msg"
    ]
    ++ args;
in
{ helpers, ... }: {
  settings.spawn-at-startup = [
    noctalia
  ];

  settings.window-rules = [
    {
      matches = [
        { app-id = "dev.noctalia.Noctalia"; }
      ];
      open-floating = true;
      default-column-width = {
        fixed = 1080;
      };
      default-window-height = {
        fixed = 920;
      };
    }
  ];

  settings.layer-rules = [
    {
      matches = [
        { namespace = "^noctalia-backdrop"; }
      ];
      place-within-backdrop = true;
    }
  ];

  settings.switch-events = {
    lid-close = {
      spawn = ipc [
        "session"
        "lock-and-suspend"
      ];
    };
  };

  settings.binds = with helpers; {
    "Mod+Space" = norepeat "Launcher" {
      spawn = ipc [
        "panel-toggle"
        "launcher"
      ];
    };

    "Mod+Shift+L" = norepeat "Lock screen" {
      spawn = ipc [
        "session"
        "lock"
      ];
    };

    "Mod+Shift+P" = norepeat "Power menu" {
      spawn = ipc [
        "panel-toggle"
        "session"
      ];
    };

    "XF86AudioRaiseVolume" = locked "Raise volume" {
      spawn = ipc [ "volume-up" ];
    };

    "XF86AudioLowerVolume" = locked "Lower volume" {
      spawn = ipc [ "volume-down" ];
    };

    "XF86AudioMute" = locked "Mute playback" {
      spawn = ipc [ "volume-mute" ];
    };

    "XF86MonBrightnessUp" = locked "Increase brightness" {
      spawn = ipc [ "brightness-up" ];
    };

    "XF86MonBrightnessDown" = locked "Decrease brightness" {
      spawn = ipc [ "brightness-down" ];
    };
  };
}
