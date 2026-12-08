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
  den.quirks.theme.description = "Resolved base16 theme attrset";

  den.batteries.theme = {
    name = "theme";
    meta.aspect-chain = [
      "den"
      "batteries"
      "theme"
    ];
    description = "Resolve a basix base16 slug into a theme attrset.";

    __functor = _self: mkTheme;
    default = mkTheme defaultSlug;
  };

  den.aspects.theme = {
    settings.slug = lib.mkOption {
      type = lib.types.str;
      default = defaultSlug;
    };

    includes = [
      ({ den, host, ... }: {
        theme = [ (den.batteries.theme host.settings.theme.slug) ];
      })
    ];
  };

  den.schema.host.includes = [ den.aspects.theme ];
}
