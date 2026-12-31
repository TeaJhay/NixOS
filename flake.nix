{
  outputs = {self, ...} @ args: let
    inputs = (import ./.tack) {
      overrides = args.tackOverrides or {};
    };
    inherit (inputs.nixpkgs) lib;
    lib' = import ./lib {inherit lib inputs self;};
    inherit (lib') mkFlake;
  in
    mkFlake {
      inherit self inputs;
      lib = lib';
    };
}
