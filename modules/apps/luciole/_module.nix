{
  config,
  lib,
  wlib,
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

  mkTomlConstruct = value: validate: {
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
          ${lib.optionalString validate ''
            ${lib.getExe config.package} config validate "$2.tmp"
          ''}
          mv "$2.tmp" "$2"
        ''
      else
        ''
          set -e
          ${lib.optionalString validate ''
            ${lib.getExe config.package} config validate "$1"
          ''}
          cp "$1" "$2"
        '';
  };
in
{
  imports = [ wlib.modules.default ];

  options = {
    settings = lib.mkOption {
      type = tomlType;
      default = { };
      description = ''
        Base TOML settings as an attribute set (serialized to TOML at build
        time), a raw TOML string, or a path to a TOML file. Browser defaults
        are separate from writable GUI overrides.
      '';
    };

    colors = lib.mkOption {
      type = tomlType;
      default = { };
      description = ''
        Color palette written to colors.toml. Accepts an attribute set
        (serialized to TOML at build time), a raw TOML string, or a path to a
        TOML file.
      '';
    };

    checkConfig = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Validate the base configuration at build time.";
    };
  };

  config = lib.mkMerge [
    {
      package = lib.mkDefault pkgs.luciole;
    }

    (lib.mkIf (config.settings != { }) {
      constructFiles.config = {
        relPath = "${config.binName}-config/luciole/config.toml";
      }
      // mkTomlConstruct config.settings config.checkConfig;
    })

    (lib.mkIf (config.colors != { }) {
      constructFiles.colors = {
        relPath = "${config.binName}-config/luciole/colors.toml";
      }
      // mkTomlConstruct config.colors false;
    })

    (lib.mkIf (config.settings != { } || config.colors != { }) {
      env.XDG_CONFIG_HOME = dirOf (
        dirOf (
          if config.settings != { } then
            config.constructFiles.config.path
          else
            config.constructFiles.colors.path
        )
      );
      passthru.generatedConfig = dirOf (
        dirOf (
          if config.settings != { } then
            config.constructFiles.config.outPath
          else
            config.constructFiles.colors.outPath
        )
      );
    })
  ];
}
