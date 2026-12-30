{
  lib,
  inputs,
  self,
  ...
}: let
  inherit (self.lib) assimilate;
  hosts = builtins.filter (x: x != null) (
    lib.mapAttrsToList (name: value:
      if value == "directory" && !lib.hasPrefix "_" name
      then name
      else null) (
      builtins.readDir "${self}/hosts/containers"
    )
  );
in {
  mkContainers = builtins.listToAttrs (
    map (host: {
      name = host;
      value = lib.nixosSystem {
        specialArgs = {
          inherit inputs self;
          hostName = host;
        };

        modules =
          [
            {config.networking.hostName = host;}
            (self + "/modules")
          ]
          ++ (
            assimilate (self + "/hosts/containers/${host}")
            |> lib.filter (
              p: builtins.match ".*/hosts/containers/${host}/[^/]+\\.nix" (toString p) != null
            )
          );
      };
    })
    hosts
  );
}
