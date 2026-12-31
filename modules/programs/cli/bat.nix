{
  lib,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf mkMerge;
  cfg = config.sys.cli.bat;
in {
  _class = "nixos";
  options.sys.cli.bat.enable = mkEnableOption "bat: ''cat'' replacement module";
  config = mkIf cfg.enable (mkMerge [
    {
      programs.bat = {
        inherit (cfg) enable;
      };
      environment.shellAliases = {
        cat = "bat";
      };
    }
  ]);
}
