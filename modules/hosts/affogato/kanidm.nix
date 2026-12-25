{ config, lib, ... }:
let
  meta = config.flake.meta;
  node = config.flake.dns.land.anish.idp;
  clients = lib.filter (node: node.OIDC != null) config.dns.nodes;

  scopes = [
    "openid"
    "profile"
    "email"
    "groups"
  ];
in
{
  dns.node.options.OIDC = lib.mkOption {
    default = null;
    description = "Kanidm OAuth2 client for this name";
    type = lib.types.nullOr (
      lib.types.submodule (
        { config, ... }:
        {
          options = {
            client = lib.mkOption {
              type = lib.types.str;
              description = "Client id";
            };
            display = lib.mkOption {
              type = lib.types.str;
              description = "Display name";
            };
            group = lib.mkOption {
              type = lib.types.str;
              default = "${config.client}.access";
              description = "Group allowed to log in";
            };
            callback = lib.mkOption {
              type = lib.types.str;
              default = "";
              description = "Redirect path on this name";
            };
            origins = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Redirect urls overriding callback";
            };
            extra = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
              description = "Further kanidm client options";
            };
          };
        }
      )
    );
  };

  flake.dns.land.anish.idp = {
    HOST = "affogato";
    PROXY = {
      port = 8443;
      scheme = "https"; # https://github.com/kanidm/kanidm/discussions/3455
      tunnel = true;
    };
    SECRETS =
      lib.genAttrs
        (
          [
            "kanidm-admin"
            "kanidm-idm-admin"
          ]
          ++ map (node: "kanidm-oauth2-${node.OIDC.client}") clients
        )
        (_: {
          owner = "kanidm";
          group = "kanidm";
          mode = "0440";
        });
  };

  flake.modules.nixos.affogato =
    { config, pkgs, ... }:
    {
      users.users.kanidm.extraGroups = [ "acme" ];

      services.kanidm = {
        package = pkgs.kanidmWithSecretProvisioning_1_12;

        server.enable = true;
        server.settings = {
          domain = meta.idpDomain;
          origin = meta.idpUrl;
          bindaddress = "127.0.0.1:${toString node.PROXY.port}";
          tls_chain = "/var/lib/acme/${meta.idpDomain}/fullchain.pem";
          tls_key = "/var/lib/acme/${meta.idpDomain}/key.pem";
          online_backup = {
            path = "/var/lib/kanidm/backups";
            schedule = "00 22 * * *";
            versions = 7;
          };
        };

        client.enable = true;
        client.settings.uri = meta.idpUrl;

        provision = {
          enable = true;
          adminPasswordFile = config.age.secrets.kanidm-admin.path;
          idmAdminPasswordFile = config.age.secrets.kanidm-idm-admin.path;
          autoRemove = true;

          groups = lib.listToAttrs (map (node: lib.nameValuePair node.OIDC.group { }) clients);

          persons.anish = {
            displayName = "Anish";
            mailAddresses = [ meta.email ];
            groups = map (node: node.OIDC.group) clients;
          };

          systems.oauth2 = lib.listToAttrs (
            map (
              { FQDN, OIDC, ... }:
              lib.nameValuePair OIDC.client (
                {
                  displayName = OIDC.display;
                  originUrl = if OIDC.origins != [ ] then OIDC.origins else "https://${FQDN}${OIDC.callback}";
                  originLanding = "https://${FQDN}/";
                  basicSecretFile = config.age.secrets."kanidm-oauth2-${OIDC.client}".path;
                  preferShortUsername = true;
                  scopeMaps.${OIDC.group} = scopes;
                }
                // OIDC.extra
              )
            ) clients
          );
        };
      };

      security.acme.certs."${meta.idpDomain}".reloadServices = [ "kanidm.service" ];

      systemd.tmpfiles.rules = [
        "d /var/lib/kanidm/backups 0700 kanidm kanidm -"
      ];

      systemd.services.kanidm = {
        wants = [ "acme-${meta.idpDomain}.service" ];
        after = [ "acme-${meta.idpDomain}.service" ];
      };
    };
}
