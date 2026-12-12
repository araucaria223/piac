{ inputs, den, ... }: {
  den.aspects.niri = den.batteries.wrap {
    name = "niri";

    includes = [
      den.aspects.noctalia
      den.aspects.foot

      ({ host }: {
        nixos = { config, ... }: {
          programs.niri = {
            enable = true;
            package = config.wrappers.niri.wrapper;
          };
        };
      })
    ];

    wrapperModule =
      {
        wlib,
        pkgs,
        config,
        lib,
        ...
      }:
      {
        imports = [
          wlib.wrapperModules.niri
          ./_binds.nix
        ];

        extraSettings = [
          { animations.slowdown = 0.5; }
        ];

        settings = {
          include = ./shaders/pixelate.kdl;

          xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

          spawn-at-startup = [
            "noctalia"
            [
              "foot"
              "--server"
            ]
          ];

          hotkey-overlay.skip-at-startup = _: { };

          debug.honor-xdg-activation-with-invalid-serial = _: { };

          cursor = {
            xcursor-theme = "${pkgs.phinger-cursors}/share/icons/phinger-cursors-dark";
            xcursor-size = 20;
          };

          input = {
            keyboard.xkb.layout = "us";

            touchpad = {
              tap = _: { };
              dwt = _: { };
              dwtp = _: { };
              click-method = "clickfinger";
              drag = true;
            };

            trackball = {
              scroll-method = "on-button-down";
              scroll-button = 279;
            };

            focus-follows-mouse = _: { };
          };

          gestures.hot-corners.off = _: { };

          prefer-no-csd = _: { };

          layout = with config.theme.palette; {
            gaps = 5;
            background-color = base00;

            focus-ring = {
              width = 2;
              active-color = base0D;
              inactive-color = base03;
              urgent-color = base0C;
            };
          };

          window-rules = [
            { geometry-corner-radius = 5; }
            { clip-to-geometry = true; }
          ];
        };
      };
  };
}
