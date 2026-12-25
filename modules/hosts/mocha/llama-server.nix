{ config, ... }:
let
  meta = config.flake.meta;
  ports = config.flake.ports;
in
{
  unfree = [ "open-webui" ];

  flake.modules.nixos.mocha =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      llama-cpp = pkgs.llama-cpp-rocm;

      mkServer =
        name:
        {
          model,
          port,
          extraFlags ? [ ],
          context ? 8192,
        }:
        {
          description = "llama.cpp ${name}";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          environment.ROCR_VISIBLE_DEVICES = "0";
          serviceConfig = {
            Type = "simple";
            DynamicUser = true;
            SupplementaryGroups = [
              "render"
              "video"
            ];
            Restart = "on-failure";
            RestartSec = 5;
            StateDirectory = "llama-server-${name}";
            ExecStart = lib.concatStringsSep " " (
              [
                "${llama-cpp}/bin/llama-server"
                "--host 127.0.0.1"
                "--port ${toString port}"
                "-hf ${model}"
                "-c ${toString context}"
                "-np 1"
              ]
              ++ extraFlags
            );
            Environment = [
              "LLAMA_CACHE=/var/lib/llama-server-${name}"
              "HOME=/var/lib/llama-server-${name}"
            ];
          };
        };
    in
    {
      age.secrets.open-webui-oauth.file = ../../../secrets/open-webui-oauth.age;

      environment.sessionVariables.LLAMA_CPP_BASE_URL = "http://127.0.0.1:${toString ports.llama-server-chat}";

      systemd.services.llama-server-chat = mkServer "chat" {
        model = "mudler/gemma-4-26B-A4B-it-heretic-APEX-GGUF:I-Compact";
        port = ports.llama-server-chat;
        context = 65536;
        extraFlags = [
          "--flash-attn on"
          "--cache-type-k q8_0"
          "--cache-type-v q8_0"
          "--no-mmproj-offload"
        ];
      };

      services.open-webui = {
        enable = true;
        host = "127.0.0.1";
        port = 3000;
        environmentFile = config.age.secrets.open-webui-oauth.path;
        environment = {
          HOME = "/var/lib/open-webui";
          ENABLE_OLLAMA_API = "False";
          ENABLE_OPENAI_API = "True";
          OPENAI_API_BASE_URLS = "http://127.0.0.1:${toString ports.llama-server-chat}/v1;http://127.0.0.1:4000/v1";
          OPENAI_API_KEYS = "none;unused";
          WEBUI_URL = "https://chat.${meta.tailnetDomain}";
          ENABLE_OAUTH_SIGNUP = "True";
          OAUTH_PROVIDER_NAME = "Kanidm";
          OAUTH_CLIENT_ID = "open-webui";
          OAUTH_SCOPES = "openid email profile";
          OPENID_PROVIDER_URL = "${meta.idpUrl}/oauth2/openid/open-webui/.well-known/openid-configuration";
          OAUTH_CODE_CHALLENGE_METHOD = "S256";
        };
      };

      services.webProxy.sites.chat = "reverse_proxy http://127.0.0.1:3000";
    };
}
