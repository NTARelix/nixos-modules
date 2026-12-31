# Containers: rootless Podman (https://podman.io/) for daily use, Docker as a backup behind sudo.
# Configured directly in this file with NixOS.
# `docker`, `docker compose` and `docker-compose` run Podman with the user's own permissions.
# `docker-rooted` runs the real Docker through sudo; its images and volumes are separate.
{ pkgs, ... }:
let
  # Under WSL2 mirrored networking, Docker jumps to its DNAT chain from nat/PREROUTING with
  # no loopback exclusion — unlike its nat/OUTPUT rule, which carries `! -d 127.0.0.0/8`.
  # Connections from the Windows host arrive via PREROUTING, get rewritten into the bridge
  # network, and the reply cannot return over the mirrored loopback, so Windows clients
  # (DBeaver, browsers) time out on every published port. Returning early for loopback
  # destinations lets the connection terminate on docker-proxy instead, which is reachable.
  # Delete-then-insert keeps the rule at position 1 and idempotent, since Docker re-adds its
  # own jump whenever the daemon restarts.
  loopback-dnat-bypass = pkgs.writeShellScript "docker-loopback-dnat-bypass" ''
    ${pkgs.iptables}/bin/iptables -t nat -D PREROUTING -d 127.0.0.0/8 -j RETURN 2>/dev/null || true
    ${pkgs.iptables}/bin/iptables -t nat -I PREROUTING 1 -d 127.0.0.0/8 -j RETURN
  '';

  docker-is-podman = pkgs.writeShellScriptBin "docker" ''
    exec /run/current-system/sw/bin/podman "$@"
  '';
  docker-rooted = pkgs.writeShellScriptBin "docker-rooted" ''
    exec sudo /run/current-system/sw/bin/docker "$@"
  '';
in
{
  virtualisation.podman.enable = true;
  virtualisation.containers = {
    registries.search = [ "docker.io" ];
    containersConf.settings.engine.compose_warning_logs = false;
  };

  # Membership of the docker group equals root, so nobody is in it.
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  environment.systemPackages = [
    pkgs.docker-compose
    docker-rooted
  ];
  # User packages come before system packages in PATH, so `docker` finds Podman.
  users.users.nixos.packages = [ docker-is-podman ];
  environment.extraInit = ''
    if [ -z "$DOCKER_HOST" ] && [ -S "$XDG_RUNTIME_DIR/podman/podman.sock" ]; then
      export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
    fi
  '';

  systemd.services.docker-loopback-dnat-bypass = {
    description = "Skip Docker DNAT for loopback so the Windows host can reach published ports";
    after = [ "docker.service" ];
    partOf = [ "docker.service" ];
    wantedBy = [ "docker.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${loopback-dnat-bypass}";
      ExecStop = "${pkgs.iptables}/bin/iptables -t nat -D PREROUTING -d 127.0.0.0/8 -j RETURN";
    };
  };
}
