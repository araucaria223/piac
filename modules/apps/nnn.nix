{ den, ... }: {
  den.aspects.nnn = den.batteries.wrap {
    name = "nnn";

    wrapperModule = { pkgs, wlib, ... }: {
      imports = [ wlib.modules.default ];

      package = pkgs.nnn;

      overrides = [
        {
          type = "override";
          data = {
            withNerdIcons = true;
          };
        }
      ];

      env = {
        NNN_OPTS = "aeEfHuxz";
        NNN_TRASH = "gomi";
        NNN_COLORS = "12341234";
        NNN_TMPFILE = "/tmp/.lastd";
      };

      runtimePkgs = [
        pkgs.gomi
      ];
    };
  };
}
