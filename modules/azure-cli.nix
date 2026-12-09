{ pkgs, ... }:
let
  ext = pkgs.azure-cli.extensions;
in
{
  # Packages
  environment.systemPackages = [
    (pkgs.azure-cli.withExtensions [
      ext.azure-devops
      # containerapp pins kubernetes==24.2.0, older than nixpkgs ships
      (ext.containerapp.overridePythonAttrs { pythonRelaxDeps = [ "kubernetes" ]; })
      ext.log-analytics
      ext.rdbms-connect
    ])
  ];
}
