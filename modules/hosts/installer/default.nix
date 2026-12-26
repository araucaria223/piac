{ den, self, ... }: {
  den.hosts.x86_64-linux.installer = { };

  den.aspects.installer = {
    includes = [
      den.aspects.shells.fish
      den.aspects.wireless
    ];

    nixos =
      {
        modulesPath,
        pkgs,
        config,
        ...
      }:
      {
        imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];
        environment.etc."nixos-config".source = self;
        environment.systemPackages = with pkgs; [
          disko
          nixos-facter
          mkpasswd
        ];

        users.users.nixos.shell = config.wrappers.fish.wrapper;
      };
  };
}
