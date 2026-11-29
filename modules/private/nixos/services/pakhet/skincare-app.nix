{ config, inputs, pkgs, ... }:

let
  host = "skincare-app-alpha.opsplaza.com";
in
{
  sops.secrets = {
    skincare_alpha_secret_key_base.restartUnits = [ "skin-cloud.service" ];
    mailgun_sending_key_opsplaza.restartUnits = [ "skin-cloud.service" ];
  };

  services.skin-cloud = {
    enable = true;
    package = inputs.skincare-app.packages.${pkgs.stdenv.hostPlatform.system}.backend;
    inherit host;
    port = 4100;
    grpcPort = 51051;
    secretKeyBaseFile = config.sops.secrets.skincare_alpha_secret_key_base.path;

    mailgun = {
      domain = "m.opsplaza.com";
      from = "Skin Scanner <scanner@m.opsplaza.com>";
      baseUrl = "https://api.eu.mailgun.net/v3";
      apiKeyFile = config.sops.secrets.mailgun_sending_key_opsplaza.path;
    };
  };

  services.nginx.virtualHosts.${host}.acmeRoot = "/var/lib/acme/acme-challenge";
  security.acme.certs.${host} = {
    inheritDefaults = false;
    email = config.security.acme.defaults.email;
  };
}
