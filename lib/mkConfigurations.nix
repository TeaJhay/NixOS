{
  lib,
  inputs,
  self,
  ...
}: let
  inherit (self.lib) mapHosts containerNames assimilate;

  /**
  Build the NixOS system for one host.

  The host's directory is `hosts/containers/<host>` for containers and
  `hosts/<host>` otherwise. The system includes `modules/` from the flake
  and every `.nix` file found by `assimilate` in the host's directory,
  except those under `users/<user>/xdg/`.

  # Type

  ```
  mkHost :: String -> NixosSystem
  ```

  # Arguments

  - [host] The host's directory name, also used as `networking.hostName`.

  # Example

  ```nix
  mkHost "NixBeast"
  ```

  # Note

  Modules receive `inputs`, `self` and `hostName` as extra arguments.
  */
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

  /**
  NixOS configurations for every host in `mapHosts`, keyed by host name
  and built with `mkHost`.

  # Type

  ```
  mkConfigurations :: AttrSet NixosSystem
  ```

  # Example

  ```nix
  nixosConfigurations = self.lib.mkConfigurations;
  ```
  */
  mkConfigurations = lib.genAttrs mapHosts mkHost;
in {
  inherit mkConfigurations;
}
