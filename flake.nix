{
  outputs = {self} @ args: let
    inputs = (import ./.tack) {
      overrides = args.tackOverrides or {};
    };
    inherit (inputs.nixpkgs) lib;
    inherit (self.lib) mkHosts mkContainers;
    lib' = import ./lib {inherit lib inputs self;};
  in {
    lib = lib';
    nixosConfigurations = mkHosts // mkContainers;
  };
}
