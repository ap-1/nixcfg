{ config, inputs, ... }:
{
  flake.dns.land.anish.ts.affogato = {
    SYSTEM.platform = "x86_64-linux";
    A = "100.64.0.11";
    AAAA = "fd7a:115c:a1e0::b";
    PUBLIC = {
      A = "167.233.47.157";
      AAAA = "2a01:4f8:1c18:fd::1";
    };
    TUNNEL = "57460d10-8d73-4518-846e-099860cb6200"; # cloudflared tunnel create affogato
    SSH = {
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJuVngSRaPAgi3U7p3QQkItSHEga9Dh4kmzFdeEMhWz root@affogato";
      mldsaKeyFile = ../../data/host-keys/affogato.mldsa44-ed25519.pub;
    };
    NIX = {
      maxJobs = 1;
      cores = 3;
      ietsWorkers = 4;
    };
    DNSCRYPT.relays = [
      "anon-tidepeers"
      "dnscry.pt-anon-nuremberg-ipv4"
      "anon-cs-de"
      "dnscry.pt-anon-frankfurt02-ipv4"
    ];
  };

  flake.modules.nixos.affogato = {
    imports = with inputs.srvos.nixosModules; [
      server
      hardware-hetzner-cloud
    ];

    age.identityPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];

    services.cloud-init.enable = false;

    # cloud-init is off, so configure the hetzner interface for systemd-networkd
    systemd.network.networks."30-wan" = {
      matchConfig.Name = "enp1s0"; # hetzner cloud virtio NIC
      networkConfig.DHCP = "ipv4";
      address = [ "${config.dns.hosts.affogato.PUBLIC.AAAA}/64" ];
      routes = [ { Gateway = "fe80::1"; } ]; # hetzner link-local gateway
    };

    services.openssh = {
      openFirewall = false;
      settings.PasswordAuthentication = false;
    };

    networking.firewall = {
      interfaces.tailscale0.allowedTCPPorts = [ 22 ];
      allowedTCPPorts = [ 22 ];
    };

    system.stateVersion = "26.11";
    home-manager.users.anish.home.stateVersion = "26.11";
  };
}
