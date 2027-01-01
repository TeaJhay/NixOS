{
  lib,
  pkgs,
  config,
  inputs,
  ...
}: let
  inherit (lib.modules) mkIf mkMerge;
  inherit (lib) mkDefault;
  cfg = config.sys;
in {
  _class = "nixos";
  imports = [
    # include NixOS-WSL modules
    inputs.nixos-wsl.nixosModules.default
  ];
  config = mkMerge [
    {
      wsl.enable = mkDefault false;
    }
    (mkIf (cfg.role == "wsl")
      {
        # NOTE: hardcodes user to be "nixos". I don't have a problem with this, wouldn't hurt to have a way to have defaultUser = sys.users.<user> though I wouldn't know how to handle a single attr set without hardcoding it.
        sys.users.nixos.role = "admin";
        # NixOS-WSL specific options are documented on the NixOS-WSL repository:
        # https://github.com/nix-community/NixOS-WSL
        wsl = {
          enable = true;
          defaultUser = "nixos";
        };
        networking.useNetworkd = lib.mkForce false;
        networking.useDHCP = lib.mkDefault true;
        systemd.network.enable = lib.mkForce false;
        nix.settings = {
          experimental-features = [
            "flakes"
            "nix-command"
            "pipe-operators"
          ];
        };
        programs = {
          nh = {
            enable = true;
            package = inputs.nh.packages.${pkgs.stdenv.hostPlatform.system}.default;
            clean = {
              enable = true;
              extraArgs = "--keep-since 1d --keep 1";
            };
            flake = "/persistent/nixos/"; # sets NH_OS_FLAKE variable for you
          };
          tack = {
            enable = true;
            nixConfTokens = true;
          };
        };
      })
  ];
}
