# Networking

The fleet runs on a self-hosted [headscale](https://headscale.net/) control plane on affogato. Hosts connect to `https://headscale.anish.land`.

## Joining a host

Hosts join as the OIDC user `i@anish.land` by logging in through the browser:

```
sudo tailscale up --login-server=https://headscale.anish.land
```

## DNS

Every host resolves through dnscrypt-proxy, which sends lookups to Quad9 through anonymized DNSCrypt relays picked per host by latency.

MagicDNS uses `base_domain = ts.anish.land`, so nodes resolve as `<host>.ts.anish.land`. Service aliases that aren't nodes are headscale `extra_records` generated from the sites each host proxies on the tailnet.

Nodes get certificates for their `ts.anish.land` names through `tailscale cert`. headscale answers the DNS-01 challenge in the `anish.land` Cloudflare zone.

## Access

The headscale policy allows traffic between all nodes and auto-approves exit nodes owned by `i@anish.land`. Tailscale SSH is disabled on all hosts in favor of OpenSSH. On servers, SSH listens only on the `tailscale0` interface.
