{
  lib,
  self,
  pkgs,
  config,
  ...
}: let
  inherit (self.lib) mkModule;
  inherit (lib) mkIf;
  cfg = config.sys.services.ssh;
in {
  _class = "nixos";
  imports = [
    (mkModule {
      name = "ssh";
      description = "Enable and configure openssh service + sshfs and lazyssh";
      type = "services";
    })
  ];

  config = mkIf cfg.enable {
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
  };
}
