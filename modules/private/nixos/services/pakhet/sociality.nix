{ config, inputs, pkgs, ... }:

{
  sops.secrets.socialitey_admin_password = { mode = "0400"; };
  sops.secrets.socialitey_secret_key_base = { mode = "0400"; };
  sops.templates."socialitey.env" = {
    mode = "0400";
    restartUnits = [ "socialitey.service" ];
    content = ''
      ADMIN_PASSWORD=${config.sops.placeholder.socialitey_admin_password}
      SECRET_KEY_BASE=${config.sops.placeholder.socialitey_secret_key_base}
    '';
  };

  services.socialitey = {
    enable = true;
    package = inputs.sociality.packages.${pkgs.stdenv.hostPlatform.system}.default;
    hostName = "sociality.runekist.com";
    environmentFile = config.sops.templates."socialitey.env".path;
    nginx = {
      enable = true;
      mode = "dns-01";
      dnsProvider = "cloudflare";
      dnsEnvironmentFile = config.sops.secrets.cloudflare_api_key.path;
    };
  };
}
