{
  description = "Araucaria223's personal infrastructure";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake
      {
        inherit inputs;
        self = self // {
          inherit inputs;
        };
      }
      {
        imports = [
          (inputs.import-tree ./modules)
        ];
      };
}
