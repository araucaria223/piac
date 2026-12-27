{ den, ... }: {
  den.aspects.driftwm = den.batteries.wrap {
    name = "driftwm";

    wrapperModule = { pkgs, inputs', ... }: {
      imports = [ ./_module.nix ];

      package = inputs'.driftwm.packages.default;

      settings.focus_follows_mouse = true;
    };
  };
}
