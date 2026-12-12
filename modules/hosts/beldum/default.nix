{ self, inputs, ... }: {
  flake.nixosConfigurations.beldum = inputs.nixpkgs.lib.nixosSystem {
    modules = [ self.nixosModules.beldum ];
  };
}
