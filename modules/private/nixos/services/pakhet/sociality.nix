{ config, inputs, lib, pkgs, ... }:

let
  host = "sociality.runekist.com";
  # The owner can provision the Google client after registering the deployed callback.
  encryptedKeys = "\n" + builtins.readFile ../../../../../secrets/pakhet.yaml;
  youtubeKeys = [ "socialitey_youtube_client_id" "socialitey_youtube_client_secret" ];
  hasSecret = key: lib.hasInfix "\n${key}:" encryptedKeys;
  youtubeReady = builtins.all hasSecret youtubeKeys;
  youtubeComments = hasSecret "socialitey_youtube_public_api_key";
in
{
  sops.secrets.socialitey_admin_password = { mode = "0400"; };
  sops.secrets.socialitey_secret_key_base = { mode = "0400"; };
  sops.secrets.socialitey_youtube_client_id = lib.mkIf youtubeReady { mode = "0400"; };
  sops.secrets.socialitey_youtube_client_secret = lib.mkIf youtubeReady { mode = "0400"; };
  sops.secrets.socialitey_youtube_public_api_key = lib.mkIf youtubeComments { mode = "0400"; };
  sops.templates."socialitey.env" = {
    mode = "0400";
    restartUnits = [ "socialitey.service" ];
    content = ''
      ADMIN_PASSWORD=${config.sops.placeholder.socialitey_admin_password}
      SECRET_KEY_BASE=${config.sops.placeholder.socialitey_secret_key_base}
    '' + lib.optionalString youtubeReady ''
      YOUTUBE_CLIENT_ID=${config.sops.placeholder.socialitey_youtube_client_id}
      YOUTUBE_CLIENT_SECRET=${config.sops.placeholder.socialitey_youtube_client_secret}
    '' + lib.optionalString youtubeComments ''
      YOUTUBE_PUBLIC_API_KEY=${config.sops.placeholder.socialitey_youtube_public_api_key}
    '';
  };

  services.socialitey = {
    enable = true;
    package = inputs.sociality.packages.${pkgs.stdenv.hostPlatform.system}.default;
    hostName = host;
    environmentFile = config.sops.templates."socialitey.env".path;
    nginx = {
      enable = true;
      mode = "http-01";
    };
  };

  services.nginx.virtualHosts.${host}.acmeRoot = "/var/lib/acme/acme-challenge";
  security.acme.certs.${host} = {
    inheritDefaults = false;
    email = config.security.acme.defaults.email;
  };
}
