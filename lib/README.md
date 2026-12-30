<!-- markdownlint-disable MD033 -->

# Library (self.lib)

<!--toc:start-->

- [Library (self.lib)](#library-selflib)
  - [Targets:](#targets)

<!--toc:end-->

Moving to a uniform lib conventions and rules. Also adding/removing some to
streamline config that little bit more:

## Targets

• packages.<system>.<name>. Derivations built with nix build. Use .default for
the primary package. • apps.<system>.<name>. Runnable app attribute sets ({ type
= "app"; program = "<store-path>"; }) executed via nix run. Use .default for the
primary app. • devShells.<system>.<name>. Environment derivations entered via
nix develop. Use .default for the primary shell. • checks.<system>.<name>. Test
and lint derivations built and verified during nix flake check. •
formatter.<system>. A single derivation whose executable runs when you invoke
nix fmt. • legacyPackages.<system>.<nested>.... Unchecked nested attribute sets
of derivations (primarily used by nixpkgs to expose large package trees). •
bundlers.<system>.<name>. Functions (drv -> drv) used by nix bundle to convert
derivations into standalone artifacts (use .default for the default bundler). •
nixosConfigurations.<hostname>. Evaluated NixOS system attribute sets
(containing .config.system.build.toplevel) consumed by nixos-rebuild. •
nixosModules.<name>. Reusable NixOS module functions or attribute sets (use
.default for the main module). • overlays.<name>. Nixpkgs overlay functions
(final: prev: { ... }, use .default for the main overlay). • templates.<name>.
Project scaffolding definitions ({ path = ./.; description = "..."; }) used by
nix flake init -t (use .default for the default template). •
hydraJobs.<job>.<system>. Nested derivation targets built by Hydra CI.
