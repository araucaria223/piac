{ den, inputs, lib, ... }: {
  den.batteries.wrapped = {
    name = "wrapped";
    meta.aspect-chain = [ "den" "batteries" "wrapped" ];
    description = "Build a nix-wrapper-modules package with theme fragments.";
    __functor = _self: pkgs: wrapperModule: extra:
      (inputs.nix-wrapper-modules.lib.evalModule {
        inherit pkgs;
        modules = [ wrapperModule { config = extra; } ];
      }).config.package;
  };
}