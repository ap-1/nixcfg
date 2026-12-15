{ config, ... }:
let
  meta = config.flake.meta;
in
{
  flake.modules.nixos.mocha-networking = { config, pkgs, ... }: {
    networking.hostName = "mocha";

    # TODO: not in linux-firmware yet (https://gitlab.com/kernel-firmware/linux-firmware/-/merge_requests/946)
    hardware.firmware = [
      (pkgs.runCommandLocal "mt7927-bt-firmware" { } ''
        install -Dm644 ${./BT_RAM_CODE_MT6639_2_1_hdr.bin} \
          "$out/lib/firmware/mediatek/mt7927/BT_RAM_CODE_MT6639_2_1_hdr.bin"
      '')
    ];

    networking.wireless.iwd.settings.DriverQuirks.PowerSaveDisable = "mt7925e";

    age.secrets.cloudflare-dns.file = ../../../secrets/cloudflare-dns.age;

    services.webProxy = {
      domain = meta.tailnetDomain;
      wildcard = true;
      tailnetOnly = true;
      tokenFile = config.age.secrets.cloudflare-dns.path;
    };

    # mDNS discovery
    services.avahi = {
      enable = true;
      nssmdns4 = true; # allows system to resolve .local addresses
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false; # broadcasts sunshine/moonshine
        publish-addresses = true; # broadcasts this machine's IP
      };
    };
  };
}
