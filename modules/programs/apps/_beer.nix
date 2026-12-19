{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.apps.beer;
in {
  options.sys.apps.beer.enable = mkEnableOption "Beer: A terminal worth pouring time into";
  config = mkIf cfg.enable {
    environment.systemPackages = [
      inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
