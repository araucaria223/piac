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
        wrapperModule ? null,
        install ? true,
        sandbox ? null,
        ...
      }@args:
      let
        passthrough = builtins.removeAttrs args [
          "name"
          "wrapperModule"
          "install"
          "sandbox"
        ];
      in
      {
        nixos =
          {
            host,
            inputs',
            pkgs,
            config,
            integrations,
            ...
          }:
          let
            mkNixPak = inputs.nixpak.lib.nixpak {
              inherit (pkgs) lib;
              inherit pkgs;
            };

            basePackage =
              if wrapperModule == null then
                pkgs.${name}
              else
                (inputs.wrappers.lib.evalModules {
                  modules = [
                    {
                      config = {
                        inherit pkgs;
                        _module.args.inputs' = inputs';
                      };

                      options.theme = lib.mkOption {
                        default = den.batteries.theme host.settings.theme.slug;
                      };
                    }

                    wrapperModule
                  ]
                  ++ map (e: e.${name} or { }) integrations;
                }).config.wrapper;

            finalPackage =
              if sandbox == null then
                basePackage
              else
                (mkNixPak {
                  specialArgs.npmod = inputs.nixpak.nixpakModules;
                  config = { sloth, ... }: {
                    imports = [ sandbox ];
                    app.package = lib.mkDefault basePackage;
                  };
                }).config.env;
          in
          {
            options.wrappers.${name}.wrapper = lib.mkOption {
              type = lib.types.package;
              readOnly = true;
            };

            config.wrappers.${name}.wrapper = finalPackage;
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
