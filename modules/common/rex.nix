{ inputs, ... }:
{
  flake.modules.nixos.common = {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex = {
      enable = true;
      user = "anish";
      group = "users";
      socketMode = "0600";
      extraListen = [ "tailnet://:7297" ];
      # rex nodes owned by oidc user
      tailnetAllowIdentified = true;
    };

    systemd.services.rex = {
      wants = [ "tailscale-online.target" ];
      after = [ "tailscale-online.target" ];
      restartIfChanged = false;
    };

    environment.sessionVariables.REX_RUNTIME_DIR = "/run/rex";

    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 7297 ];
  };
}
