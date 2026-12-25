{
  flake.hosts = {
    cortado = {
      system = "aarch64-darwin";
      desktop = true;
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN58RgxMAtPo7du0WeUKvhSx05rcBHqSHI9M0txrvsV8";
      maxJobs = 6;
      cores = 4;
      ietsWorkers = 8;
      dnsRelays = [
        "anon-cs-dc"
        "dnscry.pt-anon-atlanta-ipv4"
        "dnscry.pt-anon-toronto02-ipv4"
        "dnscry.pt-anon-detroit-ipv4"
      ];
      tailnet = {
        ipv4 = "100.64.0.9";
        ipv6 = "fd7a:115c:a1e0::9";
      };
    };
    macchiato = {
      system = "aarch64-linux";
      desktop = true;
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOYheUYlQZYREPgEKC/LEhgDLgzO0axxm5vTrzIBGIKg root@macchiato";
      maxJobs = 6;
      cores = 4;
      ietsWorkers = 8;
      dnsRelays = [
        "anon-cs-dc"
        "dnscry.pt-anon-atlanta-ipv4"
        "dnscry.pt-anon-toronto02-ipv4"
        "dnscry.pt-anon-detroit-ipv4"
      ];
      tailnet = {
        ipv4 = "100.64.0.5";
        ipv6 = "fd7a:115c:a1e0::5";
      };
    };
    mocha = {
      system = "x86_64-linux";
      desktop = true;
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFBu43o7nsVIt9KB1hpc+vCEY1CkROhQ01ZulhwtEs2j root@ap-1";
      mldsaHostKeyFile = ./host-keys/mocha.mldsa44-ed25519.pub;
      maxJobs = 8;
      cores = 8;
      ietsWorkers = 12;
      dnsRelays = [
        "anon-cs-dc"
        "dnscry.pt-anon-chicago-ipv4"
        "anon-cs-il"
        "dnscry.pt-anon-atlanta-ipv4"
      ];
      tailnet = {
        ipv4 = "100.64.0.10";
        ipv6 = "fd7a:115c:a1e0::a";
      };
    };
    affogato = {
      system = "x86_64-linux";
      desktop = false;
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJuVngSRaPAgi3U7p3QQkItSHEga9Dh4kmzFdeEMhWz root@affogato";
      mldsaHostKeyFile = ./host-keys/affogato.mldsa44-ed25519.pub;
      maxJobs = 1;
      cores = 3;
      ietsWorkers = 4;
      dnsRelays = [
        "anon-tidepeers"
        "dnscry.pt-anon-nuremberg-ipv4"
        "anon-cs-de"
        "dnscry.pt-anon-frankfurt02-ipv4"
      ];
      tailnet = {
        ipv4 = "100.64.0.11";
        ipv6 = "fd7a:115c:a1e0::b";
      };
      publicIpv4 = "167.233.47.157";
      publicIpv6 = "2a01:4f8:1c18:fd::1";
      cloudflareTunnel = "57460d10-8d73-4518-846e-099860cb6200"; # cloudflared tunnel create affogato
    };
  };
}
