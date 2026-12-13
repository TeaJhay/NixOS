{
  lib,
  self,
  inputs,
  ...
}: let
  inherit (import ./assimilate.nix {inherit lib;}) assimilate;
  inherit (lib.lists) remove;

  functions =
    assimilate ./.
    |> remove ./default.nix;
in
  lib.mergeAttrsList (map (path: import path {inherit lib inputs self;}) functions)
