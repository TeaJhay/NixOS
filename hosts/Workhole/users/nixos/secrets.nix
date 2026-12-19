{
  lib,
  pkgs,
  inputs,
  ...
}: let
  inherit (lib) fileContents;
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
      "${hostSecrets}/keys/identities.txt" # Path to your age private key
    ];
    recipientAliases = {
      nixos = fileContents "${inputs.secrets}/keys-public/nixos.pub"; # Public key or path to (useful if using pq)
    };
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
