{flake, ...}:
builtins.listToAttrs (map (host: {
    name =
      if builtins.match ".*-NixLC" host != null
      then "hosts/containers/${host}/default.nix"
      else "hosts/${host}/default.nix";
    value = flake.nixosConfigurations.${host};
  }) (builtins.filter (host: host != "NixBeast")
    (builtins.attrNames flake.nixosConfigurations)))
