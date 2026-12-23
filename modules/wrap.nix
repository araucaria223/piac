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

            evaluated = inputs.wrappers.lib.evalModules {
              modules = [
                {
                  config.pkgs = pkgs;

                  options.theme = lib.mkOption {
                    default = den.batteries.theme host.settings.theme.slug;
                  };
                }

                wrapperModule
              ]
              ++ map (e: e.${name} or { }) integrations;
            };

            wrapper =
              if sandbox == null then
                evaluated.config.wrapper
              else
                (mkNixPak {
                  specialArgs.npmod = inputs.nixpak.nixpakModules;
                  config = { sloth, ... }: {
                    imports = [ sandbox ];
                    app.package = evaluated.config.wrapper;
                  };
                }).config.env;
          in
          {
            options.wrappers.${name}.wrapper = lib.mkOption {
              type = lib.types.package;
              readOnly = true;
            };

            config.wrappers.${name}.wrapper = wrapper;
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
