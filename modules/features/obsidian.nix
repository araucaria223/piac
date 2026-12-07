{den, inputs, ...}: {
  den.aspects.obsidian = let
    wrapper = { wlib, pkgs, ... }: {
      imports = [wlib.modules.default];
      package = pkgs.obsidian;

      runtimePkgs = [
        (pkgs.texliveSmall.withPackages (ps:
          with ps; [
            luatex
            lualatex-math
          ]))
        pkgs.pandoc
      ];
    };
  in {
    includes = [
      (den.batteries.unfree ["obsidian"])

      ({host, user}: {
        user = {pkgs, ...}: {
          packages = [(den.batteries.wrapped pkgs wrapper { })];
        };

        persistHome.directories = [".config/obsidian"];
      })
    ];

    packages = {pkgs, ...}: {
      obsidian = den.batteries.wrapped pkgs wrapper { };
    };
  };

  den.schema.flake-system.includes = [den.aspects.obsidian];
}
