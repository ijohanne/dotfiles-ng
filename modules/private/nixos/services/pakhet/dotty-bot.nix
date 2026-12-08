{ config, ... }:

let
  restartUnits = [ "discord-ai-bot.service" ];
in
{
  sops.secrets = {
    openai_discord_bot_secret_key = { inherit restartUnits; };
    openai_discord_bot_openai_key = { inherit restartUnits; };
    openai_discord_bot_discord_key = { inherit restartUnits; };
    openai_discord_bot_admin_pass = { inherit restartUnits; };
  };

  sops.templates.openai-discord-bot-database-url = {
    content = "postgresql:///discord-ai-bot?host=/run/postgresql&user=discord-ai-bot";
    inherit restartUnits;
  };

  services.postgresql = {
    ensureDatabases = [ "discord-ai-bot" ];
    ensureUsers = [{ name = "discord-ai-bot"; ensureDBOwnership = true; }];
  };

  services.postgresqlBackup = {
    enable = true;
    databases = [ "discord-ai-bot" ];
  };

  services.discord-ai-bot = {
    enable = true;
    settings.database_backend = "postgres";
    settings.dm_server_aliases = {
      main = 1213159044894826496;
      sk7 = 1309899633983492116;
    };
    settings.research_capture_channels = [
      {
        guild_id = "1309899633983492116";
        channel_id = "1503526638393102458"; # member-list
      }
    ];
    settings.limits = {
      timeout_seconds = 180;
      max_tool_calls = 12;
      max_tool_result_bytes = 131072;
      max_output_tokens = 32768;
    };
    credentialFiles = {
      DATABASE_URL = config.sops.templates.openai-discord-bot-database-url.path;
      OAUTH_ENCRYPTION_KEY = config.sops.secrets.openai_discord_bot_secret_key.path;
      OPENAI_API_KEY = config.sops.secrets.openai_discord_bot_openai_key.path;
      DISCORD_BOT_TOKEN = config.sops.secrets.openai_discord_bot_discord_key.path;
      ADMIN_PASSWORD = config.sops.secrets.openai_discord_bot_admin_pass.path;
    };
    nginxHelper = {
      enable = true;
      domain = "dotty-bot.unixpimps.net";
    };
  };
}
