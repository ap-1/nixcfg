{
  flake.dns.land.anish.ts.mocha.SECRETS = {
    cliproxyapi-api-key = { };
    cliproxyapi-management = { };
  };

  flake.modules.nixos.mocha =
    {
      config,
      ...
    }:
    {
      services.cliproxyapi = {
        enable = true;
        settings = {
          host = "127.0.0.1";
          port = 8317;
          api-keys = [ { _secret = config.age.secrets.cliproxyapi-api-key.path; } ];
          remote-management = {
            allow-remote = false;
            disable-control-panel = true;
            secret-key._secret = config.age.secrets.cliproxyapi-management.path;
          };
        };
      };
    };
}
