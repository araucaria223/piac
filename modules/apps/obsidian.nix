{ den, inputs, ... }: {
  den.aspects.editors.obsidian = den.batteries.wrap {
    name = "obsidian";
    includes = [
      (den.batteries.unfree [ "obsidian" ])

      ({ host, user }: {
        persist.home.directories = [ ".config/obsidian" ];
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
