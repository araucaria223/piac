{
  inputs,
  lib,
  den,
  ...
}:
{
  den.aspects.rebuild.apps =
    { pkgs, ... }:
    let
      nh = inputs.wrappers.wrappers.nh.wrap {
        inherit pkgs;
        flake = inputs.self.outPath;
      };
    in
    {
      switch = {
        type = "app";
        program = lib.getExe (
          pkgs.writeShellApplication {
            name = "rebuild-and-switch";
            text = ''
              ${lib.getExe nh} os switch
            '';
          }
        );
      };

      boot = {
        type = "app";
        program = lib.getExe (
          pkgs.writeShellApplication {
            name = "rebuild-and-add-to-bootloader";
            text = ''
              ${lib.getExe nh} os boot
            '';
          }
        );
      };

      build = {
        type = "app";
        program = lib.getExe (
          pkgs.writeShellApplication {
            name = "build-config";
            text = ''
              ${lib.getExe nh} os build
            '';
          }
        );
      };
    };

  den.schema.flake-system.includes = [ den.aspects.rebuild ];
}
