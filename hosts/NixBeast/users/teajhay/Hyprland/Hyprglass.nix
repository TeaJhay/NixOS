{
  inputs,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) system;

  hyprglass =
    inputs.hyprland.inputs.nixpkgs.legacyPackages.${system}.callPackage
    ({
      lib,
      stdenv,
      fetchFromGitHub,
      pkg-config,
      wayland-scanner,
      wayland,
      hyprland,
    }:
      stdenv.mkDerivation (finalAttrs: {
        pname = "hyprglass";
        version = "b4a302e3714c73e8d0ac78df61775708cfe47a17";
        hash = "sha256-h14/n+YZV3NnGDMzCOV1GkTltCcoSATlkv4VNjP0gAI=";

        src = fetchFromGitHub {
          owner = "hyprnux";
          repo = "hyprglass";
          rev = "${finalAttrs.version}";
          hash = "${finalAttrs.hash}";
        };

        nativeBuildInputs = [pkg-config wayland-scanner];
        buildInputs = [hyprland wayland] ++ hyprland.buildInputs;

        makeFlags = ["HYPRGLASS_VERSION=${finalAttrs.version}"];

        installPhase = ''
          runHook preInstall
          install -Dm755 hyprglass.so $out/lib/libhyprglass.so
          runHook postInstall
        '';

        meta = {
          homepage = "https://github.com/hyprnux/hyprglass";
          description = "Hyprland plugin that adds blur, lens, diffraction and refraction effects to transparent windows";
          license = lib.licenses.gpl3;
          platforms = lib.platforms.linux;
        };
      }))
    {
      hyprland = inputs.hyprland.packages.${system}.hyprland;
    };
in {
  #environment.systemPackages = [hyprglass];
}
