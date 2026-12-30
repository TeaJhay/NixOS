# Trilium

My password manager. Running via a Nix-LXC, served over HTTPS with Authentik as
login method.

## Specs

| Component   | Specification |
| ----------- | ------------- |
| **CPU**     | 1 vCPU        |
| **RAM**     | 512 MiB       |
| **SWAP**    | 512 MiB       |
| **Storage** | 5 GiB         |

## Config

- [`trilium.nix`](/modules/services/homelab/trilium.nix): Configured
  vaultwarden, relevent services and networking

## Dependencies

- **Authentik:** handles login (the master password still decrypts the vault)
- **Caddy:** handles HTTPS

## Notes
