{ inputs, lib, ... }: {
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem = { config, ... }: {
    pre-commit = {
      check.enable = false;
      settings.hooks = {
        check-toml.enable = true;
        treefmt = {
          enable = true;
          entry = lib.getExe config.treefmt.build.wrapper;
        };
      };
    };

    devShells.default = config.pre-commit.devShell;
  };
}
