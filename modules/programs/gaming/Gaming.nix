{
  lib,
  pkgs,
  config,
  inputs,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (lib.modules) mkIf;
  cfg = config.sys.gaming.general;
in {
  options.sys.gaming.general.enable = mkEnableOption "general gaming settings, including steam, heroic, proton management, dualsense rules and etc";
  config = mkIf cfg.enable {
    programs.gamemode.enable = true;
    programs.steam = {
      enable = true;
      protontricks.enable = true;
      package = inputs.millennium.packages.${pkgs.stdenv.hostPlatform.system}.millennium-steam;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
    hardware = {
      uinput.enable = true;
      steam-hardware.enable = true;
      bluetooth = {
        enable = true;
        settings = {
          General = {
            Experimental = true;
          };
        };
      };
    };

    environment.systemPackages = with pkgs; [
      heroic
      protonplus
      amethyst-mod-manager-unfree
    ];

    boot.kernelModules = [
      "ntsync"
      "hid-playstation"
    ];
    services.udev = {
      packages = with pkgs; [
        game-devices-udev-rules
      ];
      extraRules = ''
        KERNEL=="ntsync", MODE="0644"
        ATTRS{name}=="DualSense Edge Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
        ATTRS{name}=="Sony Interactive Entertainment DualSense Edge Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
      '';
    };
    environment.sessionVariables = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
    };
  };
}
