{
  description = "Araucaria223's personal infrastructure";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
    in
    inputs.flake-parts.lib.mkFlake
      {
        inherit inputs;
        # Awaiting removal https://github.com/hercules-ci/flake-parts/pull/357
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
