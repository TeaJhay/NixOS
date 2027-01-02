{lib, ...}: let
  inherit (lib.attrsets) mapAttrsToList optionalAttrs;

  /**
  Turn an attribute set of attribute sets into a list, storing each key
  in its value as `name`.

  # Type

  ```
  toList :: AttrSet -> [AttrSet]
  ```

  # Arguments

  - [attrs] An attribute set whose values are all attribute sets.

  # Example

  ```nix
  toList {
    alice = { admin = true; };
    bob = { admin = false; };
  }
  => [
    { name = "alice"; admin = true; }
    { name = "bob"; admin = false; }
  ]
  ```

  # Note

  The list is ordered by key. Any existing `name` in a value is replaced.
  */
  toList = mapAttrsToList (name: value: value // {inherit name;});

  /**
  Build a project definition for a flake repository, with one jobset for
  each entry in `expressions`.

  # Type

  ```
  flakeProject :: {
    url :: String,
    description :: String,
    expressions :: AttrSet String,
    systems :: [String] | Null ?
  } -> AttrSet
  ```

  # Arguments

  - [url] Repository URL, returned as `repository_url`.
  - [description] Description of the project.
  - [expressions] Maps each jobset name to its Nix expression.
  - [systems] Systems set on every jobset. Defaults to `["x86_64-linux"]`. Use `null` to leave the field out.

  # Example

  ```nix
  flakeProject {
    url = "https://github.com/example/repo";
    description = "Example project";
    expressions = { packages = "packages"; };
  }
  => {
    description = "Example project";
    repository_url = "https://github.com/example/repo";
    jobsets = [
      {
        name = "packages";
        nix_expression = "packages";
        systems = [ "x86_64-linux" ];
      }
    ];
  }
  ```
  */

  flakeProject = {
    url,
    description,
    expressions,
    systems ? ["x86_64-linux"],
  }: {
    inherit description;
    repository_url = url;
    jobsets =
      mapAttrsToList (name: nix_expression:
        {
          inherit name nix_expression;
        }
        // optionalAttrs (systems != null) {inherit systems;})
      expressions;
  };
in {
  inherit flakeProject toList;
}
