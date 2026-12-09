{
  den,
  inputs,
  lib,
  ...
}:
{
  den.batteries.wrap = {
    name = "wrap";
    meta.aspect-chain = [
      "den"
      "batteries"
      "wrap"
    ];

    __functor =
      _self:
      {
        name,
        wrapperModule,
        extraArgs ? { },
      }:
      let
        wrapper = inputs.wrappers.lib.evalModule wrapperModule;
      in
      {
        # default package variant
        packages = { pkgs, ... }: {
          ${name} = wrapper.config.wrap (
            {
              inherit pkgs;
              theme = den.batteries.theme.default;
            }
            // extraArgs
          );
        };

        # per-host package variant
        host = { host }: {
          packages = { pkgs, theme, ... }: {
            "${name}-${host.name}" =
              wrapper.config.wrap {
                inherit pkgs;
                theme = builtins.head theme;
              }
              // extraArgs;
          };
        };

        # installation of per-host package variant
        provides.to-users = { host, user, ... }: {
          user = { pkgs, config, ... }: {
            packages = [
              inputs.self.packages.${host.system}."${name}-${host.name}"
            ];
          };
        };
      };
  };
}
