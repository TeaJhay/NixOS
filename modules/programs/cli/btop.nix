{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  inherit (lib.lists) any;
  inherit (lib.strings) hasPrefix;
  inherit (config.sys.hardware) modules;

  cfg = config.sys.cli.btop;

  isNvidia = any (hasPrefix "gpu/nvidia") modules;
  isAmd = any (hasPrefix "gpu/amd") modules;

  basePackage =
    if isNvidia
    then pkgs.btop-cuda
    else if isAmd
    then pkgs.btop-rocm
    else pkgs.btop;

  package = basePackage.overrideAttrs (old: {
    patches =
      (old.patches or [])
      ++ [
        (pkgs.fetchpatch {
          url = "https://raw.githubusercontent.com/NotAShelf/nyxexprs/refs/heads/main/pkgs/btop/patches/normalize_processes.patch";
          hash = "sha256-mqnH5DmiJT5BNP3WzCjc1DjbIkGxt0u+PpPfmb9HAas=";
        })
      ];
  });
in {
  _class = "nixos";
  options.sys.cli.btop.enable = mkEnableOption "btop: A monitor of resources";

  config = mkIf cfg.enable {
    environment.systemPackages = [package];
  };
}
