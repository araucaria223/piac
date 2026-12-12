{ inputs, den, ... }: {
  den.aspects.nh =
    let
      nh = inputs.wrappers.wrappers.nh.eval {
        flake = inputs.self.outPath;
      };
    in
    {
      includes = [
        ({ host, user }: {
          user = { pkgs, ... }: {
            packages = [
              (nh.config.wrap { inherit pkgs; })
            ];
          };
        })
      ];

      packages = { pkgs, ... }: {
        nh = nh.config.wrap { inherit pkgs; };
      };
    };

  den.schema.flake-system.includes = [ den.aspects.nh ];
}
