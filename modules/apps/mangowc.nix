{ den, ... }: {
  den.aspects.mangowc = den.batteries.wrap {
    name = "mangowc";

    wrapperModule = { wlib, ... }: {
      imports = [ wlib.wrapperModules.mangowc ];

      settings =
        let
          mod = "Alt";
        in
        {
          bindn = [
            "${mod},Q,killclient"
            "${mod}+SHIFT,Q,killclient,force"

            "${mod},F,setkeymode,resize"
          ];

          key_mode.resize.bind = [
            "NONE,Left,resizewin,-10,0"
            "NONE,Right,resizewin,+10,0"
            "NONE,Escape,setkeymode,default"
          ];
        };
    };
  };
}
