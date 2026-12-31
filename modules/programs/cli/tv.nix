{
  lib,
  pkgs,
  inputs,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.cli.tv;
in {
  _class = "nixos";
  options.sys.cli.tv.enable = mkEnableOption "Television: A very fast, portable and hackable fuzzy finder for the terminal";
  config = mkIf cfg.enable {
    nixpkgs.overlays = [
      (_final: prev: {
        nix-search-tv = inputs.nix-search-tv.packages.${prev.stdenv.hostPlatform.system}.default;
      })
    ];
    environment = {
      systemPackages = with pkgs; [
        television
        nix-search-tv
      ];
    };
  };
}
