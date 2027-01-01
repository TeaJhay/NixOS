{
  lib,
  inputs,
  self,
  ...
}: let
  inherit (self.lib) mapHosts containerNames assimilate;

  mkHost = host: let
    hostDir =
      if builtins.elem host containerNames
      then self + "/hosts/containers/${host}"
      else self + "/hosts/${host}";

    isUserXdg = p:
      builtins.match "/users/[^/]+/xdg(/.*)?"
      (lib.removePrefix (toString hostDir) (toString p))
      != null;
  in
    lib.nixosSystem {
      specialArgs = {
        inherit inputs self;
        hostName = host;
      };

      modules =
        [
          {config.networking.hostName = host;}
          (self + "/modules")
        ]
        ++ lib.filter (p: !isUserXdg p) (assimilate hostDir);
    };

  mkConfigurations = lib.genAttrs mapHosts mkHost;
in {
  inherit mkConfigurations;
}
