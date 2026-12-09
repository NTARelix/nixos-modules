# nixos-unstable, for packages missing from or outdated in the stable channel.
import (builtins.fetchTarball {
  url = "https://github.com/NixOS/nixpkgs/archive/f13cc2263db2091fb4650f8029eb334455cbde33.tar.gz";
}) { config.allowUnfreePredicate = pkg: builtins.elem (pkg.pname or "") [ "claude-code" ]; }
