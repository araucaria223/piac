{
  den,
  inputs,
  lib,
  ...
}:
{
  options.flake.formatter = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = { };
  };

  options.flake.checks = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = { };
  };

  config.flake.formatter = lib.genAttrs den.systems (
    system: inputs.self.checks.${system}.pre-commit-check.formatter
  );

  config.flake.checks = lib.genAttrs den.systems (system: {
    pre-commit-check = inputs.git-hooks.lib.${system}.run {
      src = inputs.self;
      hooks = {
        nixfmt.enable = true;
        nil.enable = true;
        check-toml.enable = true;
      };
    };
  });

  config.flake.devShells = lib.genAttrs den.systems (system: {
    default =
      let
        pkgs = inputs.nixpkgs.legacyPackages.${system};
        inherit (inputs.self.checks.${system}.pre-commit-check) shellHook enabledPackages;
      in
      pkgs.mkShell {
        inherit shellHook;
        buildInputs = enabledPackages;
      };
  });

}
