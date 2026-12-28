{
  lib,
  config,
  ...
}: let
  inherit (lib) elem;
  inherit (lib.modules) mkIf;
in
  mkIf (elem "peripherals/logitech" config.sys.hardware.modules) {
    hardware.logitech.wireless.enable = true;
    services.ratbagd.enable = true;
    nixpkgs.overlays = [
      (_final: prev: {
        solaar = prev.solaar.override {
          python3Packages =
            prev.python3Packages
            // {
              hid-parser = prev.python3Packages.hid-parser.overridePythonAttrs (old: {
                postPatch =
                  (old.postPatch or "")
                  + ''
                    substituteInPlace pyproject.toml \
                      --replace-fail "'flit_core >=3.2,<4'" "'flit_core'"
                  '';
              });
            };
        };
      })
    ];
    programs.solaar.enable = true;
  }
