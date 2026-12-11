{
  lib,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.apps.localsend;
in {
  options.sys.apps.localsend.enable = mkEnableOption "localsend: Open source cross-platform alternative to AirDrop";
  config = mkIf cfg.enable {
    programs.localsend = {
      enable = true;
    };
  };
}
