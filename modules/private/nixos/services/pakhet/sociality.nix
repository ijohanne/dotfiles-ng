{ config, inputs, pkgs, ... }:

let
  host = "sociality.runekist.com";
in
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
