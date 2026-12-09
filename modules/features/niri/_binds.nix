{
  config,
  pkgs,
  lib,
  ...
}:
{
  settings.binds =
    let
      ipc =
        args:
        [
          config.noctalia
          "msg"
        ]
        ++ args;

      bind = title: content: _: {
        inherit content;
        props.hotkey-overlay-title = title;
      };

      norepeat = title: content: _: {
        inherit content;
        props = {
          hotkey-overlay-title = title;
          repeat = false;
        };
      };

      locked = title: content: _: {
        inherit content;
        props = {
          hotkey-overlay-title = title;
          allow-when-locked = true;
        };
      };

      window =
        action: direction:
        let
          obj =
            if
              builtins.elem direction [
                "up"
                "down"
              ]
            then
              "window"
            else
              "column";
        in
        norepeat "${lib.toSentenceCase action} ${obj} ${direction}" (
          lib.mapAttrs' (_n: v: lib.nameValuePair "${action}-${obj}-${direction}" v) {
            _ = _: { };
          }
        );
    in
    {
      "Mod+Space" = norepeat "Launcher" {
        spawn = ipc [
          "panel-toggle"
          "launcher"
        ];
      };

      "Mod+Return" = norepeat "Terminal" {
        spawn = [ (lib.getExe config.terminal) ];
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

      "Mod+Q" = norepeat "Close window" {
        close-window = _: { };
      };
      "Mod+T" = norepeat "Toggle floating" {
        toggle-window-floating = _: { };
      };
      "Mod+F" = norepeat "Fullscreen window" {
        fullscreen-window = _: { };
      };
      "Mod+Shift+F" = norepeat "Windowed fullscreen" {
        toggle-windowed-fullscreen = _: { };
      };
      "Mod+M" = norepeat "Maximise column" {
        maximize-column = _: { };
      };

      "Mod+Equal" = bind "Increase column width" {
        set-column-width = "+10%";
      };

      "Mod+Minus" = bind "Decrease column width" {
        set-column-width = "-10%";
      };

      "Mod+Shift+Equal" = bind "Increase window height" {
        set-window-height = "+10%";
      };

      "Mod+Shift+Minus" = bind "Decrease window height" {
        set-window-height = "-10%";
      };

      "Mod+Left" = window "focus" "left";
      "Mod+Down" = window "focus" "down";
      "Mod+Up" = window "focus" "up";
      "Mod+Right" = window "focus" "right";

      "Mod+H" = window "focus" "left";
      "Mod+J" = window "focus" "down";
      "Mod+K" = window "focus" "up";
      "Mod+L" = window "focus" "right";

      "Mod+Ctrl+Left" = window "move" "left";
      "Mod+Ctrl+Down" = window "move" "down";
      "Mod+Ctrl+Up" = window "move" "up";
      "Mod+Ctrl+Right" = window "move" "right";

      "Mod+Ctrl+H" = window "move" "left";
      "Mod+Ctrl+J" = window "move" "down";
      "Mod+Ctrl+K" = window "move" "up";
      "Mod+Ctrl+L" = window "move" "right";

      "Mod+Home" = window "focus" "first";
      "Mod+End" = window "focus" "last";
      "Mod+Ctrl+Home" = window "move" "to-first";
      "Mod+Ctrl+End" = window "move" "to-last";

      "Mod+G" = window "focus" "first";
      "Mod+SemiColon" = window "focus" "last";
      "Mod+Ctrl+G" = window "move" "to-first";
      "Mod+Ctrl+SemiColon" = window "move" "to-last";

      "Mod+WheelScrollRight" = window "focus" "right";
      "Mod+WheelScrollLeft" = window "focus" "left";
      "Mod+Ctrl+WheelScrollRight" = window "move" "right";
      "Mod+Ctrl+WheelScrollLeft" = window "move" "left";

      "Mod+Escape" = _: {
        props = {
          hotkey-overlay-title = "Escape keybind inhibitor";
          allow-inhibiting = false;
        };

        content.toggle-keyboard-shortcuts-inhibit = _: { };
      };

      "Mod+S" = norepeat "Screenshot (region)" { screenshot = _: { }; };
      "Mod+Shift+S" = norepeat "Screenshot (window)" {
        screenshot-window = _: { };
      };
      "Print" = norepeat "Screenshot (screen)" { screenshot-screen = _: { }; };
    }
    // builtins.listToAttrs (
      builtins.concatMap (
        x:
        let
          wksp = toString x;
        in
        [
          {
            name = "Mod+${wksp}";
            value = _: {
              props = {
                hotkey-overlay-title = "Focus workspace ${wksp}";
                repeat = false;
              };

              content = {
                focus-workspace = x;
              };
            };
          }
          {
            name = "Mod+Shift+${wksp}";
            value = _: {
              props = {
                hotkey-overlay-title = "Move window to workspace ${wksp}";
                repeat = false;
              };

              content = {
                move-window-to-workspace = x;
              };
            };
          }
        ]
      ) (lib.range 1 9)
    );
}
