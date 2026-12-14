{ config, pkgs, lib, modules, ... }:

let
  network = modules.private.inventory.network { inherit lib; };
in
{
  services.roundcube = {
    enable = true;
    hostName = "webmail.unixpimps.net";
    plugins = [
      "managesieve"
      "markasjunk"
      "identity_select"
      "additional_message_headers"
      "show_additional_headers"
    ];
    extraConfig = ''
      $config['imap_host'] = "ssl://pakhet.est.unixpimps.net";
      $config['smtp_host'] = "ssl://pakhet.est.unixpimps.net";
      $config['smtp_user'] = "%u";
      $config['smtp_pass'] = "%p";
    '';
  };

  services.dovecot2.settings = {
    default_vsz_limit = "2G";
    # Override the mailserver module's legacy format to enable the CVE-2026-40017 fix.
    dovecot_storage_version = lib.mkForce "2.4.5";
  };

  services.postfix.settings.main = {
    relayhost = [ "[10.100.0.8]:2525" ];
  };

  services.rspamd.locals."greylist.conf".text = ''
    whitelisted_ip = "${pkgs.writeText "greylist-whitelist-ip.map" ''
      ${network.hosts.pakhet.ip}
      ${network.hosts.pakhet.ip6}
    ''}";
  '';

  mailserver = {
    enable = true;
    enablePop3 = false;
    enablePop3Ssl = true;
    enableImapSsl = true;
    enableImap = false;
    enableManageSieve = true;
    fqdn = "pakhet.est.unixpimps.net";
    domains = network.mailDomains;
    virusScanning = true;
    accounts = {
      "ij@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_ij.path;
        aliases = [
          "ij@shouldidrink.today"
        ];
      };
      "brother-hallway@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_brother_hallway.path;
      };
      "ij@nordic-t.me" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_ij.path;
      };
      "mj@nordic-t.me" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_mj.path;
        aliases = [ "mj@unixpimps.net" ];
      };
      "no-reply@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_no_reply.path;
      };
      "themailer@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_themailer.path;
      };
      "alertmanager@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_alertmanager.path;
      };
      "k111-vanguards@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_k111_vanguards.path;
      };
      "k111agw@unixpimps.net" = {
        hashedPasswordFile = config.sops.secrets.mail_hashed_password_k111agw.path;
      };
    };
    forwards = {
      "sysops@unixpimps.net" = [ "ij@unixpimps.net" "mj@unixpimps.net" ];
      "hostmaster@unixpimps.net" = [ "ij@unixpimps.net" "mj@unixpimps.net" ];
      "tech@nordic-t.me" = [ "ij@nordic-t.me" "mj@nordic-t.me" ];
      "admin@nordic-t.me" = [ "ij@nordic-t.me" "mj@nordic-t.me" ];
      "sysops@nordic-t.me" = [ "ij@nordic-t.me" "mj@nordic-t.me" ];
      "hostmaster@nordic-t.me" = [ "ij@nordic-t.me" "mj@nordic-t.me" ];
      "donation@nordic-t.me" = [ "ij@nordic-t.me" ];
      "paypal@nordic-t.me" = [ "ij@nordic-t.me" ];
    };
    stateVersion = 5;
    x509.useACMEHost = config.mailserver.fqdn;
    borgbackup = {
      enable = true;
      repoLocation = "/var/borgbackup/mail";
    };
  };

  security.acme.certs."pakhet.est.unixpimps.net".extraDomainNames = [
    "r0.est.unixpimps.net"
    "pop3.unixpimps.net"
    "imap.unixpimps.net"
    "smtp.unixpimps.net"
  ];
}
