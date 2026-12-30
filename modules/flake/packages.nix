{ self, ... }:
{
  perSystem = { pkgs, system, ... }: {
    packages = {
      psuedoterm-desktop = pkgs.callPackage ../../packages/desktop-runner { };
      default = self.packages.${system}.psuedoterm-desktop;
    };
  };
}
