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
  options.sys.cli.tv.enable = mkEnableOption "Television: A very fast, portable and hackable fuzzy finder for the terminal";
  config = mkIf cfg.enable {
    nixpkgs.overlays = [
      (_final: prev: let
        oldPath = "target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1";
        changed =
          prev.television.version
          != "0.15.9"
          || !(prev.lib.hasInfix oldPath prev.television.postInstall);
      in {
        nix-search-tv = inputs.nix-search-tv.packages.${prev.stdenv.hostPlatform.system}.default;

        television =
          prev.lib.warnIf changed
          "television has changed in nixpkgs: try removing the man page overlay"
          (prev.television.overrideAttrs (old: {
            postInstall =
              builtins.replaceStrings
              [oldPath]
              ["$(find target -name tv.1 -print -quit)"]
              old.postInstall;
          }));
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
