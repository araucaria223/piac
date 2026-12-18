{
  den.aspects.plymouth = {
    nixos = { inputs', ... }: {
      boot = {
        plymouth = {
          enable = true;
          theme = "nixos-chase";
          themePackages = [ inputs'.plymouth-theme.packages.plymouth-nixos-chase ];
        };

        consoleLogLevel = 0;
        kernelParams = [
          "quiet"
          "rd.udev.log_level=3"
          "rd.systemd.show_status=auto"
        ];

        loader.timeout = 1;
      };
    };
  };
}
