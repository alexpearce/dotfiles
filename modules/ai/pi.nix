# Pi coding agent, using models from OpenRouter.
{ ... }:
{
  flake.modules.homeManager.pi =
    { lib, pkgs, ... }:
    {
      programs.pi-coding-agent = {
        enable = true;
        settings = {
          defaultProvider = "openrouter";
          defaultModel = "deepseek/deepseek-v4.1-flash-1214";
          packages = [
            "npm:pi-web-access@0.49.0"
            "npm:@juicesharp/rpiv-ask-user-question@2.16.0"
            "npm:@juicesharp/rpiv-todo@2.16.0"
            "npm:pi-open-tui@0.4.10"
          ];
        };
        # Pi's bundled catalog predates this snapshot of the model, so define
        # it explicitly with the metadata from OpenRouter's model listing.
        models.providers.openrouter = {
          api = "openai-completions";
          baseUrl = "https://openrouter.ai/api/v1";
          models = [
            {
              id = "deepseek/deepseek-v4.1-flash-1214";
              name = "DeepSeek: DeepSeek V4.1 Flash 1214";
              reasoning = true;
              thinkingLevelMap = {
                off = "none";
                minimal = null;
                low = "low";
                medium = null;
                high = "high";
                xhigh = null;
                max = "max";
              };
              input = [
                "text"
                "image"
              ];
              cost = {
                input = 0.034;
                output = 0.6;
                cacheRead = 0.0165;
                cacheWrite = 0;
              };
              contextWindow = 1048576;
              maxTokens = 943718;
              compat = {
                supportsDeveloperRole = false;
                thinkingFormat = "openrouter";
                supportsStrictMode = true;
                sendSessionAffinityHeaders = true;
                requiresReasoningContentOnAssistantMessages = true;
              };
            }
          ];
        };
      };

      home.file = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        ".pi/agent/mcp.json".source = (pkgs.formats.json { }).generate "pi-mcp.json" {
          "$schema" = "https://pi.dev/schemas/mcp.schema.json";
          mcpServers.xcode = {
            # Nix dev shells override DEVELOPER_DIR; unset it so xcrun finds the
            # Xcode selected by xcode-select.
            command = "/usr/bin/env";
            args = [
              "-u"
              "DEVELOPER_DIR"
              "/usr/bin/xcrun"
              "mcpbridge"
            ];
            exposure = "direct";
          };
        };
      };
    };
}
