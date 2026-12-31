<!-- markdownlint-disable MD033 -->

# Library (self.lib)

<!--toc:start-->

- [Library (self.lib)](#library-selflib)
  - [Flake Outputs](#flake-outputs)
  - [self.lib functions](#selflib-functions)

<!--toc:end-->

## Flake Outputs

- devShells.<system>.<name>. Environment entered via nix develop. Environment
  has `nvf` and `nix-search-tv`
- packages.<system>.<name>. pacakges I used or manage. NVF config and forked
  nix-search-tv.
- formatter.<system>. Runs `pkgs.alejandra` on files when running nix fmt.
- checks.<system>.<name>. Test suite. Checks `devShells`, `packages` and
  `nixosConfigurations` when running nix flake check.
- overlays.<name>. Nixpkgs overlay that adds `packages` to `pkgs`
- nixosModules.<name>. Reusable NixOS modules, import the specific one or
  `.default` for all.
- hjemModules.<name>. Reusable hjem modules, import the specific one or
  `.default` for all.
- nixosConfigurations.<hostname>. Nixos configurations/hosts.
- hydraJobs.<job>.<system>.<optional>. Targeted builds for CI. Includes
  `nixosConfigurations`, `devShells` and `packages`.

  ## self.lib functions

  - fill in later I'm lazy
