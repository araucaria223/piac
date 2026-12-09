{
  inputs,
  lib,
  den,
  ...
}:
let
  defaultSlug = "everforest";

  mkTheme = slug: rec {
    inherit (inputs.basix.schemeData.base16."${slug}") palette name;
    paletteNoHash = builtins.mapAttrs (_: lib.removePrefix "#") palette;
  };
in
{
  den.batteries.theme = {
    name = "theme";
    meta.aspect-chain = [
      "den"
      "batteries"
    ];
    default = mkTheme defaultSlug;
    __functor = _self: slug: mkTheme slug;
  };

  den.aspects.theme.settings.slug = lib.mkOption {
    type = lib.types.str;
    default = defaultSlug;
  };

  den.schema.host.includes = [ den.aspects.theme ];
}
