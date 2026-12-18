# OpenCode, using models from OpenRouter.
{ config, ... }:
let
  inherit (config.owner) username;
in
{
  flake.modules.homeManager.opencode =
    { lib, pkgs, ... }:
    {
      programs.opencode = {
        enable = true;
        settings = {
          model = "openrouter/deepseek/deepseek-v4.1-flash-1214";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          mcp.servers.xcode = {
            type = "local";
            # Nix dev shells override DEVELOPER_DIR; unset it so xcrun finds the
            # Xcode selected by xcode-select.
            command = [
              "/usr/bin/env"
              "-u"
              "DEVELOPER_DIR"
              "/usr/bin/xcrun"
              "mcpbridge"
            ];
            protocol = "legacy";
          };
        };
      };
    };

  flake.modules.darwin.opencode =
    { config, ... }:
    let
      keyPath = config.age.secrets.opencode.path;
    in
    {
      age.secrets.opencode = {
        file = ../../secrets/opencode.age;
        owner = username;
        mode = "0400";
      };

      home-manager.sharedModules = [
        {
          programs.fish.interactiveShellInit = ''
            if test -r ${keyPath}
              set -gx OPENROUTER_API_KEY (string trim < ${keyPath})
            end
          '';
        }
      ];
    };
}
