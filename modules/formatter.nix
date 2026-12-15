{
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.treefmt.flakeModule ];

  perSystem.treefmt = {
    flakeCheck = false;

    programs = {
      nixfmt.enable = true;
      statix.enable = true;

      shfmt.enable = true;
      prettier.enable = true;
      taplo = {
        enable = true;
        includes = [ ".tack/pins.toml" ];
      };
    };

    settings.global.excludes = [
      "flake.lock"
      ".tack/**"
      "*/facter.json"
    ];
  };
}
