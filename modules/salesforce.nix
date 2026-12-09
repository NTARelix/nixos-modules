{ pkgs, ... }:
let
  sf-cli = pkgs.stdenv.mkDerivation rec {
    pname = "sf-cli";
    version = "2.162.6";
    src = pkgs.fetchurl {
      url = "https://github.com/salesforcecli/cli/releases/download/${version}/sf-v${version}-3134e8f-linux-x64.tar.gz";
      hash = "sha256-M/vYf4/MdpRSYPomrhh4spcKCxlm0y72+wx/3gw1ktk=";
    };
    installPhase = ''
      mkdir -p $out
      cp -r . $out/sf
      mkdir -p $out/bin
      ln -s $out/sf/bin/sf $out/bin/sf
    '';
  };
in
{
  environment.systemPackages = [ sf-cli ];
}
