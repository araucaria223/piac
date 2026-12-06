{den, inputs, self, ...}: {
  den.aspects.obsidian = {
    includes = [
      (den.batteries.unfree ["obsidian"])
    ];

    persistHome = ".config/obsidian";

    packages = {pkgs, ...}: {
      obsidian = inputs.wrappers.lib.wrapPackage
        ({ wlib, ... }: {
          inherit pkgs;
          package = pkgs.obsidian;

          runtimePkgs = [
            (pkgs.texliveSmall.withPackages (ps:
              with ps; [
                luatex
                lualatex-math
              ]))
            pkgs.pandoc
          ];
        });
    };

    user = {pkgs, ...}: {
      packages = [self.packages.${pkgs.stdenv.hostPlatform.system}.obsidian];
    };
  };

  den.schema.flake-system.includes = [den.aspects.obsidian];
}