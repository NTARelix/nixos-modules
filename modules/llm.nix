{ pkgs, ... }:
let
  unstable-pkgs = import ./unstable-pkgs.nix;
in
{
  environment.systemPackages = with pkgs; [
    unstable-pkgs.claude-code
    mcp-language-server
    mcp-nixos
    pi-coding-agent
    playwright-mcp
    sox
    terraform-mcp-server
  ];
}
