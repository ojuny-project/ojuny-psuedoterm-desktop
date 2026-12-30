{ self, ... }:
{
  flake = {
    nixosModules.default = self.modules.nixos.psuedoterm-desktop;
    nixosModules.psuedoterm-desktop = self.modules.nixos.psuedoterm-desktop;
    nixosModules.psuedoterm-desktop-base = self.modules.nixos.psuedoterm-desktop-base;
    homeManagerModules.default = self.modules.homeManager.psuedoterm-desktop;
    homeModules.default = self.modules.homeManager.psuedoterm-desktop;
  };
}
