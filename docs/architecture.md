# Architecture

This config follows the [dendritic pattern](https://github.com/mightyiam/dendritic). It is a [flake-parts](https://flake.parts/) flake in which every `.nix` file in the `modules/` tree is a self-contained module, recursively imported by [`import-tree`](https://github.com/vic/import-tree). A file's path names the feature it implements and has no effect on evaluation, so files are grouped into topic directories.

## Layout

- `common/` and `desktop/` hold feature modules grouped by scope (modules applied to every host, modules applied to graphical hosts, respectively).
- `hosts/<name>/` holds modules specific to one host.
- `terranix/` holds the [terranix](https://terranix.org/) configuration for Cloudflare DNS.

## Composition

Modules add themselves to a bundle by defining `flake.modules.<class>.<bundle>`. The bundles are `common`, `desktop`, `linux-desktop`, and one for each host.

Hosts, services, and secrets are declared in `flake.dns`, a tree of domain names.

## Hosts

- `affogato` is the public NixOS VPS, running services behind cloudflared and Caddy.
- `mocha` is the NixOS desktop.
- `cortado` is nix-darwin on the MacBook.
- `macchiato` is NixOS on the MacBook, through [nixos-apple-silicon](https://github.com/nix-community/nixos-apple-silicon).

All four join the self-hosted [tailnet](networking.md). Per-host hardware is in [hosts](hosts.md).

## Exposure

Services are reached one of three ways:

- Most public services on affogato go through a [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/) at `<name>.anish.land`, proxied by cloudflared to their localhost port. affogato's IP is not exposed for these services.
- headscale and the PDS resolve directly through Cloudflare DNS to affogato and are served by Caddy, since neither works behind a Cloudflare Tunnel.
- Tailnet services resolve through the mesh's MagicDNS to their host at `<name>.ts.anish.land` and are served by that host's Caddy under one `*.ts.anish.land` ACME certificate.

## Persistence

affogato's root filesystem is a tmpfs, recreated empty on every boot; only the `/nix` and `/persist` btrfs subvolumes survive. State that must outlive a reboot is restored from `/persist` by the [preservation](https://github.com/nix-community/preservation) module. mocha, cortado, and macchiato use ordinary persistent root filesystems.

## Inputs

Inputs are pinned with [tack](https://docs.manic.systems/tack/). Each input's `nixpkgs` follows the top-level `nixpkgs` pin. Inputs that publish a binary cache keep their own `nixpkgs` so their cached builds still match.

## Deploying

Each host is built locally with `nh os switch ~/nixcfg` (aliased to `update`).

Cloudflare DNS records are applied with `nix run .#cloudflare`.
