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
      if [ $# -eq 0 ]; then
        set -- .
      fi
      exec ${pkgs.lib.getExe pkgs.alejandra} --exclude ../.tack "$@"
    '';
in {
  inherit mkFormatter;
}
