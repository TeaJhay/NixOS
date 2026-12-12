{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  cfg = config.sys.services.ssh;
in {
  config = mkMerge [
    {
      sys.services.ssh.description = "Enable and configure openssh service + sshfs and lazyssh";
    }
    (mkIf cfg.enable {
      services = {
        openssh = {
          enable = true;
          openFirewall = true;
          settings = {
            PasswordAuthentication = true;
            PermitRootLogin = "yes";
            KbdInteractiveAuthentication = true;
          };
        };
      };
      environment.systemPackages = with pkgs; [
        sshfs
        lazyssh
      ];
    })
  ];
}
