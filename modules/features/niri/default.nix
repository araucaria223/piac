{ inputs, den, ... }: {
  den.schema.flake-system.includes = [ den.aspects.niri ];
  den.default.includes = [ den.aspects.niri.host ];

  den.aspects.niri = den.batteries.wrap {
    name = "niri";
    extraArgs =
      {
        pkgs,
        host ? null,
      }:
      if host == null then
        {
          terminal = (den.aspects.foot.packages { inherit pkgs; }).foot;
          noctalia = (den.aspects.noctalia.packages { inherit pkgs; }).noctalia;
        }
      else
        {
          terminal = den.aspects.foot.host.packages."foot-${host.name}";
          noctalia = den.aspects.noctalia.host.packages."noctalia-${host.name}";
        };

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

        options = {
          theme = lib.mkOption { };
          terminal = lib.mkOption { };
          noctalia = lib.mkOption { };
        };

        config.extraSettings = [
          { animations.slowdown = 0.5; }
        ];

        config.settings = {
          include = ./shaders/pixelate.kdl;

          spawn-at-startup = [
            (lib.getExe config.noctalia)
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
