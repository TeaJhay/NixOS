{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.cli.fzf;
in {
  _class = "nixos";
  options.sys.cli.fzf.enable = mkEnableOption "fzf: command-line fuzzy finder";
  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [fzf];
    };
  };
}
