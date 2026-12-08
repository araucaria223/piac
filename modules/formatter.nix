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

  config.den.aspects.fmt.flake = {
    flake.formatter = lib.genAttrs den.systems (
      system:
      let
        pkgs = inputs.nixpkgs.legacyPackages.${system};
      in
      (inputs.treefmt-nix.lib.evalModule pkgs {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
      }).config.build.wrapper
    );
  };

  config.den.schema.flake.includes = [ den.aspects.fmt ];
}
