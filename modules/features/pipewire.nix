{
  den.aspects.pipewire = {
    includes = [
      ({ host, user }: {
        persist.home.directories = [
          ".local/state/wireplumber"
        ];
      })
    ];

    nixos = {
      security.rtkit.enable = true;

      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;
      };
    };
  };
}
