{
  den,
  inputs,
  lib,
  ...
}:
{
  den.aspects.editors.obsidian = den.batteries.wrap {
    name = "obsidian";
    includes = [
      (den.batteries.unfree [ "obsidian" ])

      ({ host, user }: {
        persist.home.directories = [ ".config/obsidian" ];
      })
    ];

    integrations = { config, ... }: {
      wlr-which-key.notes = [
        {
          key = "o";
          desc = "Obsidian";
          cmd = lib.getExe config.wrappers.obsidian.wrapper;
        }
      ];
    };

    sandbox = { sloth, pkgs, ... }: {
      imports = with inputs.nixpak.nixpakModules; [
        gui-base
        # network
      ];

      gpu.provider = lib.mkForce "nixos";

      bubblewrap = {
        bind.rw = lib.mkBefore [
          [
            (sloth.mkdir sloth.appCacheDir)
            sloth.xdgCacheHome
          ]
          [
            (sloth.mkdir (sloth.concat' sloth.appConfigDir "/obsidian"))
            (sloth.concat' sloth.xdgConfigHome "/obsidian")
          ]
          [
            (sloth.mkdir (sloth.concat' sloth.appCacheDir "/tmp"))
            "/tmp"
          ]
        ];
      };
    };

    wrapperModule = { wlib, pkgs, ... }: {
      imports = [ wlib.modules.default ];
      package = pkgs.obsidian;

      env.NIXOS_OZONE_WL = "1";

      runtimePkgs = [
        (pkgs.texliveSmall.withPackages (
          ps: with ps; [
            luatex
            lualatex-math
          ]
        ))
        pkgs.pandoc
      ];
    };
  };
}
