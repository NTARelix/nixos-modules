{ ... }:
let
  unstablePkgs = import ./unstable-pkgs.nix;
in
{
  environment.systemPackages = [ unstablePkgs.datadog-pup ];
}
