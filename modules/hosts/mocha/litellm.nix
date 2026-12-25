{
  config,
  inputs,
  ...
}:
let
  meta = config.flake.meta;
  node = config.flake.dns.land.anish.ts.litellm;
in
{
  flake.dns.land.anish.ts.litellm = {
    HOST = "mocha";
    PROXY = {
      port = 4000;
      redirects."/" = "/ui/";
    };
    OIDC = {
      client = "litellm";
      display = "LiteLLM";
      callback = "/sso/callback";
      extra.claimMaps.litellm_role = {
        joinType = "csv";
        valuesByGroup."litellm.access" = [ "proxy_admin" ];
      };
    };
    SECRETS.litellm-env = { };
  };

  flake.modules.nixos.mocha = { config, ... }: {
    imports = [ inputs.llm-pkgs.nixosModules.litellm ];

    services.postgresApps.litellm.service = "litellm";

    services.litellm = {
      enable = true;
      host = "127.0.0.1";
      inherit (node.PROXY) port;
      environmentFile = config.age.secrets.litellm-env.path;
      environment = {
        DATABASE_URL = config.services.postgresApps.litellm.url;
        PROXY_BASE_URL = "https://${node.FQDN}";
        GENERIC_CLIENT_ID = "litellm";
        GENERIC_AUTHORIZATION_ENDPOINT = "${meta.idpUrl}/ui/oauth2";
        GENERIC_TOKEN_ENDPOINT = "${meta.idpUrl}/oauth2/token";
        GENERIC_USERINFO_ENDPOINT = "${meta.idpUrl}/oauth2/openid/litellm/userinfo";
        GENERIC_CLIENT_USE_PKCE = "true";
        GENERIC_SCOPE = "openid email profile groups";
        GENERIC_USER_ID_ATTRIBUTE = "sub";
        GENERIC_USER_EMAIL_ATTRIBUTE = "email";
        GENERIC_USER_DISPLAY_NAME_ATTRIBUTE = "name";
        GENERIC_USER_ROLE_ATTRIBUTE = "litellm_role";
        AUTO_REDIRECT_UI_LOGIN_TO_SSO = "true";
      };
    };
  };
}
