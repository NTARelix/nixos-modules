let
  modules = {
    auth0-cli = import ./modules/auth0-cli.nix;
    azure-cli = import ./modules/azure-cli.nix;
    databricks-cli = import ./modules/databricks-cli.nix;
    editor = import ./modules/editor.nix;
    git = import ./modules/git.nix;
    llm = import ./modules/llm.nix;
    mermaid-cli = import ./modules/mermaid-cli.nix;
    oci = import ./modules/oci.nix;
    plantuml = import ./modules/plantuml.nix;
    playwright-cli = import ./modules/playwright-cli.nix;
    pup-cli = import ./modules/pup-cli.nix;
    salesforce = import ./modules/salesforce.nix;
    shell = import ./modules/shell.nix;
    terraform-cli = import ./modules/terraform-cli.nix;
  };
in
modules
