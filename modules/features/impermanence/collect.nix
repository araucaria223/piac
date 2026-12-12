{ lib, ... }: {
  den.aspects.impermanence.collect =
    let
      collect =
        pool: scope:
        let
          fragments = map (e: e.${scope} or { }) pool;
          keys = lib.unique (lib.concatMap lib.attrNames fragments);
        in
        lib.genAttrs keys (key: lib.unique (lib.concatMap (e: e.${scope}.${key} or [ ]) pool));
    in
    {
      nixos = { persist, host, ... }: {
        environment.persistence.${host.settings.impermanence.persistRoot} = collect persist "system";
      };

      provides.to-users = { host, user }: {
        nixos = { persist, ... }: {
          environment.persistence.${host.settings.impermanence.persistRoot}.users.${user.userName} =
            collect persist "home";
        };
      };
    };
}
