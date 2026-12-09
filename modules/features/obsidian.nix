{ den, inputs, ... }: {
  den.schema.flake-system.includes = [ den.aspects.obsidian ];
  den.default.includes = [ den.aspects.obsidian.host ];

  den.aspects.obsidian = den.batteries.wrap {
    name = "obsidian";
    themed = false;
    includes = [
      (den.batteries.unfree [ "obsidian" ])

      ({ host, user }: {
        persistHome.directories = [ ".config/obsidian" ];
      })
    ];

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
