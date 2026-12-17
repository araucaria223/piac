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

    wrapperModule = { wlib, pkgs, ... }: {
      imports = [ wlib.modules.default ];
      package = pkgs.obsidian;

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
