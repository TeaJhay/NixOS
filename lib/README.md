<!-- markdownlint-disable MD033 MD013 -->

# Library (self.lib)

<!--toc:start-->

- [Library (self.lib)](#library-selflib)
  - [mkFlake Outputs](#mkflake-outputs)
  - [self.lib functions](#selflib-functions)

<!--toc:end-->

## mkFlake Outputs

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

  NOTE: most of these `mk` functions need to be reworked for flexibilty. This is
  not the final iteration.

| Function                  | Usage                                                                                                                                                   | Inputs                                                                           | Example                                                                                                                                                                                                                                                 |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `assimilate`              | Recursively searches `path` and returns a list of all `.nix` files                                                                                      | `path`                                                                           | `assimilate ./.`                                                                                                                                                                                                                                        |
| `toList` + `flakeProject` | Takes inputs and returns a list of attrs for use in Circus CI                                                                                           | `name`, `nix_expression`, `systems` (optional)                                   | <pre class="table-code">projects = toList {<br> NVF = flakeProject {<br> url = "https://github.com/TeaJhay/NVF";<br> description = "Personal NVF configuration";<br> expressions = {<br> NVF = "packages.x86_64-linux";<br> };<br> };<br>};<br>};</pre> |
| `forAllSystems`           | Generates an attrset with one value per system in `flakeExposed`                                                                                        | `f` (a function of `system`)                                                     | `forAllSystems (system: nixpkgs.legacyPackages.${system}.hello)`                                                                                                                                                                                        |
| `getClass`                | Returns `_class` of a given file                                                                                                                        | `path`                                                                           | `getClass path`                                                                                                                                                                                                                                         |
| `getModules`              | Returns an attrset filtered by the given `_class`. attrset include each module and it's path in additional to `default` that imports all matching       | `_class` and `path`                                                              | `nixosModules = getModules "nixos" path`                                                                                                                                                                                                                |
| `mapHosts`                | Returns a list of all hosts in `/hosts` and `/hosts/containers`. Filters hosts suffixed with `_`. Additionally exposes `hostNames` and `containerNames` | Nil, list used in functions                                                      | `mkConfigurations = lib.genAttrs mapHosts mkHost;`                                                                                                                                                                                                      |
| `mkBoolModule`            | Makes an enable option of the calling attr with the inputted `default` and `name`                                                                       | `default` adn `name`                                                             | `sys.xyz = mkBoolModule "true" "xyz";`                                                                                                                                                                                                                  |
| `mkChecks`                | Returns `checks` for use with `nix flake check`                                                                                                         | Nil                                                                              | `checks = forAllSystems mkChecks;`                                                                                                                                                                                                                      |
| `mkConfigurations`        | Returns an attrset of configuration attrs for use in nixosConfigurations                                                                                | Nil                                                                              | `nixosConfigurations = mkConfigurations;`                                                                                                                                                                                                               |
| `mkDevShells`             | Creates a devShell using mkPackages to be fed into DevShells                                                                                            | Nil                                                                              | `devShells = forAllSystems mkDevShells;`                                                                                                                                                                                                                |
| `mkFlake`                 | Creates a flake by using args as inputs and passing them along to other mk<functions>                                                                   | `lib`, `self` and `inputs`                                                       | <pre class="table-code"> mkFlake {<br> inherit self inputs;<br> lib = lib';<br> };</pre>                                                                                                                                                                |
| `mkFormatter`             | Declares formatter to be used when running `nix fmt`                                                                                                    | Nil                                                                              | `formatter = forAllSystems mkFormatter;`                                                                                                                                                                                                                |
| `mkHydraJobs`             | Creates hydra jobsets to be used with Hydra and other CI systems                                                                                        | Nil                                                                              | `hydraJobs` = mkHydraJobs`                                                                                                                                                                                                                              |
| `mkModule`                | Creates a nixos module's option out of the inputs. Makes an enabled option by default, can be extended with `extra` and `child`                         | `name`, `type ? null`, `description ? null`, `extra ? _: {}` and `children ? []` | <pre class="table-code">(mkModule {<br> name = "technitium";<br> description = "Open source authoritative as well as recursive DNS server";<br> type = "services";<br> })</pre>                                                                         |
| `mkOverlays`              | Creates an overlay that adds `mkPackages` to `pkgs`                                                                                                     | Nil                                                                              | `overlays =  mkOverlays;`                                                                                                                                                                                                                               |
| `mkPackages`              | Declares packages to be exported by `mkFlake`                                                                                                           | Nil                                                                              | `packages = forAllSystems mkPackages;`                                                                                                                                                                                                                  |
