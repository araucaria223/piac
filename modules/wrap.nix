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
        install ? true,
        ...
      }@args:
      let
        passthrough = builtins.removeAttrs args [
          "name"
          "wrapperModule"
          "install"
        ];
      in
      {
        nixos =
          {
            host,
            config,
            integrations,
            ...
          }:
          {
            imports = [
              (inputs.wrappers.lib.getInstallModule {
                inherit name;
                value = [
                  {
                    options.theme = lib.mkOption {
                      default = den.batteries.theme host.settings.theme.slug;
                    };
                  }

                  wrapperModule
                ]
                ++ map (e: e.${name} or { }) integrations;
              })
            ];
          };

        provides.to-users =
          { host, user }:
          lib.optionalAttrs install {
            user = { config, pkgs, ... }: {
              packages = [ config.wrappers.${name}.wrapper ];
            };
          };
      }
      // passthrough;
  };
}
