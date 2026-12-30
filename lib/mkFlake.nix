{
  lib,
  inputs,
  self,
  ...
}: let
  inherit (self.lib) mapHosts;
in {
  mkflake = builtins.listToAttrs (
    map (host: {
      name = host;
      value = lib.nixosSystem {
        specialArgs = {
          inherit inputs self;
        };

        modules =
          [
            {config.networking.hostName = host;}
            (self + "/modules")
          ]
          ++ (
            assimilate (self + "/hosts/${host}")
            |> lib.filter (
              p: builtins.match ".*/hosts/${host}/users/[^/]+/xdg(/.*)?" (toString p) == null
            )
          );
      };
    })
    hosts
  );
}
