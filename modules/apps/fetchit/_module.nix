{
  config,
  lib,
  wlib,
  pkgs,
  ...
}:
let
  configDirRel = "share/fetchit";
  initLuaRel = "${configDirRel}/init.lua";
  logosDirRel = "${configDirRel}/logos";
  initLuaPath = "${placeholder config.outputName}/${initLuaRel}";

  hasDefaultLogo = config.logos ? "logo.txt";

  defaultLua = ''
    column_padding = 2
  ''
  + lib.optionalString hasDefaultLogo ''

    art = {
      source = "./logos/logo.txt",
    }
  ''
  + ''

    function fetch()
      return {
        columns = {
          ${lib.optionalString hasDefaultLogo "art.out,\n      "}{
            color.red(user.name .. "@" .. host.name),
            color.yellow("os:"),
            color.green("kernel:"),
            color.cyan("cpu:"),
            color.blue("gpu:"),
            color.magenta("ram:"),
          },
          {
            "",
            string.lower(os.name),
            string.lower(kernel.sysname) .. " " .. kernel.release,
            string.lower(cpu.name),
            string.lower(gpu.name),
            string.format("%.1fGB/%.1fGB (%.1f%%)", memory.used_gb, memory.total_gb, memory.percent),
          },
        },
      }
    end
  '';
in
{
  imports = [ wlib.modules.default ];

  options = {
    logos = lib.mkOption {
      type = lib.types.attrsOf (wlib.types.file pkgs);
      default = {
        "logo.txt".content = ''
           /\_/\ zZz
          ( -_- )..   ((
          >= ^ <=  '''\_))
          (__x__)-(__|-'
        '';
      };
      defaultText = lib.literalMD ''Attrset containing `"logo.txt"` with upstream `config/logos/logo.txt`.'';
      example = lib.literalExpression ''
        {
          "custom.txt".path = ./custom.txt;
          "inline.txt".content = "hello";
        }
      '';
      description = ''
        ASCII art files placed under `${logosDirRel}/<name>` inside the wrapper derivation.
        Reference them from Lua with `art = { source = "./logos/<name>" }`.
        The default generated `"init.lua".content` references `"logo.txt"` when present.
      '';
    };

    "init.lua" = lib.mkOption {
      type = lib.types.submodule {
        options = {
          content = lib.mkOption {
            type = lib.types.lines;
            default = defaultLua;
            defaultText = lib.literalMD "Default `init.lua` matching upstream `config/init.lua`, referencing `./logos/logo.txt` if present in `logos`.";
            description = ''
              Lua configuration content written to `${initLuaRel}` inside the wrapper derivation.
              Supports Nix placeholders such as `''${placeholder config.outputName}`.
              Ignored when `"init.lua".path` is set.
            '';
          };

          path = lib.mkOption {
            type = lib.types.nullOr wlib.types.stringable;
            default = null;
            description = ''
              Path to an existing `init.lua` file.
              When set, it is symlinked to `${initLuaRel}` so relative `art.source` paths resolve against `${configDirRel}`.
            '';
          };
        };
      };
      default = { };
      description = ''
        The `init.lua` configuration file passed to `fetchit` via `-c`.
      '';
    };
  };

  config = {
    package = lib.mkDefault (pkgs.callPackage ./_package.nix { });

    appendFlag = [
      [
        "-c"
        initLuaPath
      ]
    ];

    runtimePkgs = with pkgs; [
      pciutils
      gnugrep
    ];

    constructFiles.initLua = lib.mkIf (config."init.lua".path == null) {
      relPath = initLuaRel;
      inherit (config."init.lua") content;
    };

    buildCommand.fetchitFiles = {
      after = [
        "constructFiles"
        "symlinkScript"
      ];
      before = [ "runStdenvPhases" ];
      data =
        let
          configDir = "${placeholder config.outputName}/${configDirRel}";
          logosDir = "${placeholder config.outputName}/${logosDirRel}";
        in
        ''
          ${lib.optionalString (config."init.lua".path != null) ''
            mkdir -p ${lib.escapeShellArg configDir}
            ln -sf ${lib.escapeShellArg "${config."init.lua".path}"} ${lib.escapeShellArg initLuaPath}
          ''}
          ${lib.concatMapAttrsStringSep "\n" (name: file: ''
            mkdir -p "$(dirname ${lib.escapeShellArg "${logosDir}/${name}"})"
            ln -sf ${lib.escapeShellArg "${file.path}"} ${lib.escapeShellArg "${logosDir}/${name}"}
          '') config.logos}
        '';
    };

    meta = {
      description = ''
        Wrapper module for `fetchit`, a minimal C system info fetcher configured in Lua.
      '';
      platforms = lib.platforms.linux;
    };
  };
}
