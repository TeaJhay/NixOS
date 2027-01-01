{
  lib,
  pkgs,
  config,
  inputs,
  ...
}: let
  inherit (lib.modules) mkIf mkMerge;
  cfg = config.sys;
  inherit (config.security.nix-secrets) secrets;
in {
  _class = "nixos";
  config = mkMerge [
    (mkIf (cfg.role == "desktop")
      {
        nix = {
          extraOptions = ''
            !include ${secrets."gh-token".path}
          '';

          settings = {
            experimental-features = [
              "flakes"
              "nix-command"
              "pipe-operators"
            ];
          };
        };
        programs = {
          nh = {
            enable = true;
            package = inputs.nh.packages.${pkgs.stdenv.hostPlatform.system}.default;
            clean = {
              enable = true;
              extraArgs = "--keep-since 5d --keep 20";
            };
            flake = "/persistent/nixos"; # sets NH_OS_FLAKE variable for you
          };
          tack = {
            enable = true;
            nixConfTokens = true;
          };
        };
      })
  ];
}
