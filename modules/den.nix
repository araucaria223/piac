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

  den.hosts.x86_64-linux.lookfar = {
    users.araucaria = { };

    settings = {
      disk.btrfs-luks.device = "/dev/nvme0n1";
      impermanence.wipeRootOnBoot = true;
    };
  };

  den.aspects.araucaria = {
    includes = [ den.batteries.primary-user ];
  };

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
