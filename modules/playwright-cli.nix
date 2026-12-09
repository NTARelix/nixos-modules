{ lib, pkgs, ... }:
let
  playwright-cli = pkgs.buildNpmPackage rec {
    pname = "playwright-cli";
    version = "0.1.25";

    src = pkgs.fetchFromGitHub {
      owner = "microsoft";
      repo = "playwright-cli";
      tag = "v${version}";
      hash = "sha256-WCtATa/1WKl7XJxvgrbgslKdH0vh4Bf/p6VX3nGC9rQ=";
    };

    npmDepsHash = "sha256-sewzAMYMgoJTIwK/Jlejhlxh3dyozlAzfD2czioCWAo=";

    dontNpmBuild = true;

    nativeBuildInputs = [ pkgs.makeWrapper ];

    postInstall =
      let
        browserLibPath = lib.makeLibraryPath (
          with pkgs;
          [
            alsa-lib
            at-spi2-atk
            atk
            cairo
            cups
            dbus
            expat
            glib
            gobject-introspection
            libgbm
            libxkbcommon
            nspr
            nss
            pango
            stdenv.cc.cc.lib
            systemd
            libx11
            libxcomposite
            libxdamage
            libxext
            libxfixes
            libxrandr
            libxcb
            libGL
            vulkan-loader
          ]
        );
      in
      ''
        wrapProgram $out/bin/playwright-cli \
          --suffix NIX_LD_LIBRARY_PATH : "${browserLibPath}" \
          --set LD_LIBRARY_PATH "${browserLibPath}"
        sed -i "/^allowed-tools:/d" $out/lib/node_modules/@playwright/cli/node_modules/playwright-core/lib/tools/skills/playwright-cli/SKILL.md
      '';

    meta = {
      changelog = "https://github.com/microsoft/playwright-cli/releases/tag/v${version}";
      description = "Token-efficient CLI + agent skills for driving a browser with Playwright, an alternative to playwright-mcp";
      homepage = "https://github.com/microsoft/playwright-cli";
      license = lib.licenses.asl20;
      mainProgram = "playwright-cli";
    };
  };
in
{
  environment.systemPackages = [ playwright-cli ];
}
