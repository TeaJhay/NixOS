{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.apps.stremio;
in {
  _class = "nixos";
  options.sys.apps.stremio.enable = mkEnableOption "Stremio: debrid media client";
  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      stremio-linux-shell
    ];
  };
}
