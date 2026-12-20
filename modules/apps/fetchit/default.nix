{ den, lib, ... }: {
  den.aspects.fetchit = den.batteries.wrap {
    name = "fetchit";

    wrapperModule = { pkgs, ... }: {
      imports = [ ./_module.nix ];

      runtimePkgs = [ pkgs.vulkan-tools ];

      logos =
        let
          logosDir = ./logos;
        in
        builtins.listToAttrs (
          map (path: {
            name = lib.removePrefix "${toString logosDir}/" (toString path);
            value.path = path;
          }) (lib.filesystem.listFilesRecursive logosDir)
        );

      "init.lua".path = ./init.lua;

      # For lua filesystem
      env.LUA_CPATH_5_4 = "${pkgs.lua54Packages.luafilesystem}/lib/lua/5.4/?.so;;";
    };
  };
}
