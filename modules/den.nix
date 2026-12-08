{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = with inputs.den; [
    flakeModule
    flakeOutputs.apps
    flakeOutputs.packages
  ];

  den.reservedKeys = [ "settings" ];

  den.schema.host.imports = [
    {
      options.settings = lib.mkOption {
        type = import ./_settings-type.nix { inherit den lib; };
        default = { };
        description = "Per-aspect typed settings";
      };
    }
  ];

  den.default.includes = [ den.batteries.flake-scope ];
}
