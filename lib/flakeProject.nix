{lib, ...}: let
  inherit (lib.attrsets) mapAttrsToList optionalAttrs;
  toList = mapAttrsToList (name: value: value // {inherit name;});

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
