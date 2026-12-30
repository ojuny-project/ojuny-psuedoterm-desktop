{ lib, ... }:
{
  options.desktop.psuedoterm = {
    enable = lib.mkEnableOption "the Psuedoterm desktop session";
  };
}
