{
  config,
  wlib,
  lib,
  pkgs,
  ...
}:
let
  tomlType = lib.types.oneOf [
    (wlib.types.structuredValueWith {
      nullable = false;
      typeName = "TOML";
    })
    lib.types.str
    lib.types.path
  ];
in
{
  imports = [ wlib.modules.default ];

  options = {
    settings = lib.mkOption {
      type = tomlType;
      default = { };
      description = ''
        TOML settings as an attribute set, raw TOML string, or path to TOML file.
      '';
    };

    checkConfig = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Validate the config at build time";
    };
  };

  config =
    let
      value = config.settings;
    in
    lib.mkIf (config.settings != { }) {
      constructFiles.config = {
        relPath = "${config.binName}-config/config.toml";

        content =
          if builtins.isAttrs value then
            builtins.toJSON value
          else if builtins.isPath value then
            builtins.readFile value
          else
            value;

        builder =
          if builtins.isAttrs value then
            ''
              set -e
              ${pkgs.remarshal}/bin/json2toml "$1" "$2.tmp"
              ${lib.optionalString config.checkConfig ''
                ${lib.getExe config.package} --check-config --config "$2.tmp"
              ''}
              mv "$2.tmp" "$2"
            ''
          else
            ''
              set -e
              ${lib.optionalString config.checkConfig ''
                ${lib.getExe config.package} --check-config --config "$1"
              ''}
              cp "$1" "$2"
            '';
      };

      appendFlag = [
        [
          "--config"
          "${placeholder config.outputName}/${config.binName}-config/config.toml"
        ]
      ];
    };
}
