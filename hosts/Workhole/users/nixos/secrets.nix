{
  lib,
  self,
  pkgs,
  inputs,
  ...
}: let
  hostSecrets = "/persistent/nixos/secrets";
in {
  imports = [
    inputs.nix-secrets.nixosModules.default
  ];
  security.nix-secrets = {
    enable = true;
    extraPackages = with pkgs; [age];
    storage = inputs.secrets; # Relative path to your `secrets` (copied to /nix/store)
    storagePath = hostSecrets; # Absolute path to your `secrets` (copied to /nix/store)
    identityPaths = [
      "/persistent/var/lib/nix-secrets/identities.txt" # Path to your age private key
    ];
    recipientAliases = {
      nixos = lib.fileContents "${inputs.secrets}/keys-public/nixos.pub";
    };
    # Add your secrets here...
    secrets = {
      "nixos/password" = {
        recipients = ["nixos"];
        neededForUsers = true;
      };
    };
  };

  programs.gnupg.agent = {
    # started in user sessions.
    enable = true;
    enableSSHSupport = true;
    settings = {
      default-cache-ttl = 28800;
      max-cache-ttl = 28800;
      default-cache-ttl-ssh = 28800;
      max-cache-ttl-ssh = 28800;
    };
  };
}
