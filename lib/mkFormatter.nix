{
  self,
  lib,
  inputs,
  ...
}: let
  mkFormatter = system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in
    pkgs.writeShellScriptBin "fmt" ''
      exec ${pkgs.lib.getExe pkgs.alejandra} "''${@:-.}"
    '';
in {
  inherit mkFormatter;
}
