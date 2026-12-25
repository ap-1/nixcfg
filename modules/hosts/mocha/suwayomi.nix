{ config, ... }:
let
  node = config.flake.dns.land.anish.ts.suwayomi;
in
{
  flake.dns.land.anish.ts.suwayomi = {
    HOST = "mocha";
    PROXY.port = 14567;
  };

  flake.modules.nixos.mocha = { ... }: {
    services.flaresolverr = {
      enable = true;
      openFirewall = true;
    };

    services.suwayomi-server = {
      enable = true;
      settings.server = {
        ip = "127.0.0.1";
        inherit (node.PROXY) port;
        autoDownloadNewChapters = true;
        excludeEntryWithUnreadChapters = true;
        flareSolverrEnabled = true;
        flareSolverrUrl = "http://localhost:8191";
        flareSolverrAsResponseFallback = true;
        extensionRepos = [
          "https://raw.githubusercontent.com/suwayomi/tachiyomi-extension/repo/index.min.json"
          "https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json"
          "https://raw.githubusercontent.com/yuzono/cursed-manga-repo/repo/index.min.json"
        ];
      };
    };
  };
}
