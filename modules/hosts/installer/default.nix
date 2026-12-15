{ den, inputs, ... }: {
  den.hosts.x86_64-linux.installer = { };

  den.aspects.installer = {
    includes = [
      den.aspects.shells.fish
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
        environment.etc."nixos-config".source = inputs.self;
        environment.systemPackages = with pkgs; [
          disko
          nixos-facter
        ];

        users.users.nixos.shell = config.wrappers.fish.wrapper;
      };
  };
}
