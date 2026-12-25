{ config, ... }:
let
  meta = config.flake.meta;
  public = config.flake.services.public;
in
{
  flake.modules.nixos.affogato = { config, ... }: {
    age.secrets.cloudflare-dns.file = ../../../secrets/cloudflare-dns.age;

    services.webProxy = {
      domain = meta.domain;
      tokenFile = config.age.secrets.cloudflare-dns.path;
      sites = public;
    };
  };
}
