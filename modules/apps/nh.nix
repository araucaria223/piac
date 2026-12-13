{ inputs, den, ... }: {
  den.aspects.nh = den.batteries.wrap {
    name = "nh";

    wrapperModule = { wlib, ... }: {
      imports = [ wlib.wrapperModules.nh ];
      flake = inputs.self.outPath;
    };
  };
}
