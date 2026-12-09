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
        extraArgs ? (
          {
            pkgs,
            host ? null,
          }:
          { }
        ),
        includes ? [ ],
        themed ? true,
      }:
      let
        wrapper = inputs.wrappers.lib.evalModule wrapperModule;
        themeArg = theme: lib.optionalAttrs themed { inherit theme; };
      in
      {
        inherit includes;

        # default package variant
        packages = { pkgs, ... }: {
          ${name} = wrapper.config.wrap (
            {
              inherit pkgs;
            }
            // (themeArg den.batteries.theme.default)
            // extraArgs { inherit pkgs; }
          );
        };

        # per-host package variant
        host = { host }: {
          packages = { pkgs, theme, ... }: {
            "${name}-${host.name}" = wrapper.config.wrap (
              {
                inherit pkgs;
              }
              // (themeArg builtins.head theme)
              // extraArgs { inherit pkgs host; }
            );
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
