{
  config,
  inputs,
  lib,
  ...
}:
let
  username = "apallati";

  cmuvpn =
    { config, pkgs, ... }:
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "cmuvpn-connect";
          runtimeInputs = [
            inputs.cmuvpn.packages.${pkgs.stdenv.hostPlatform.system}.default
            pkgs.openconnect
            pkgs.coreutils
          ];
          text = ''
            printf '%s\0%s\0%s\0' \
              ${username} \
              "$(cat ${config.age.secrets.cmuvpn-password.path})" \
              "$(cat ${config.age.secrets.cmuvpn-passkey.path})" \
              | cmuvpn-auth \
              | sudo env "PATH=$PATH" cmuvpn
          '';
        })
      ];
    };
in
{
  flake.dns.land.anish.ts.SECRETS =
    lib.genAttrs
      [
        "cmuvpn-password"
        "cmuvpn-passkey"
      ]
      (_: {
        owner = "anish";
        hosts = lib.attrNames (lib.filterAttrs (_: host: host.SYSTEM.desktop) config.dns.hosts);
      });

  flake.modules.nixos.desktop = cmuvpn;
  flake.modules.darwin.desktop = cmuvpn;
}
