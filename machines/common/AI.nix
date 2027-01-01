{ config, lib, pkgs, ... }:
{
  options.watchtower.codex.skillsDirectory = lib.mkOption {
    type = lib.types.str;
    default = "/mnt/wt-core/watchtowerup/chloe/skills";
    description = "Absolute path to the skills directory in the local Watchtower checkout.";
  };

  config = {
    home.packages = [ pkgs.bubblewrap pkgs.socat pkgs.nodejs ];

    home.file.".hindsight/coding-agent.json".text = builtins.toJSON {
      serverMode = "self-hosted";
      apiUrl = "http://watchtower.taile1ac8f.ts.net:8889";
      apiTokenEnv = "HINDSIGHT_API_TOKEN";
      bankId = "chloe";
      dynamicBankId = false;
      gitIngest = "none";
      autoInject = "recall";
      autoInjectEveryTurns = 5;
      retainSessions = true;
      codebaseSurvey = true;
    };

    programs.zsh.envExtra = ''
      if [ -r "${config.xdg.configHome}/hindsight/token.env" ]; then
        . "${config.xdg.configHome}/hindsight/token.env"
      fi
    '';

    programs.claude-code = {
      enable = true;
      mutableSettings = true;
      settings = {
        permissions = {
          defaultMode = "auto";
          denyInsteadOfPrompting = true;
          blockWritesOutsideWorkingDirectories = true;
          disableBypassPermissionsMode = "disable";
          deny = [
            "Edit(//**/.git)"
            "Edit(//**/.git/**)"
          ];
        };
        sandbox = {
          enabled = true;
          failIfUnavailable = true;
          allowUnsandboxedCommands = false;
          autoAllowBashIfSandboxed = true;
          filesystem.denyWrite = [ ".git" ];
          network.allowedDomains = [
            "github.com"
            "api.github.com"
            "raw.githubusercontent.com"
            "cache.nixos.org"
          ];
        };
      };
    };

    programs.codex = {
      enable = true;
      mutableSettings = true;
      settings = {
        model = "gpt-6.1-sol";
        model_reasoning_effort = "medium";
        service_tier = "default";
        approval_policy = "never";
        sandbox_mode = "workspace-write";
        sandbox_workspace_write.network_access = true;

        mcp_servers.hindsight.env_vars = [ "HINDSIGHT_API_TOKEN" ];

        features = {
          daemon_auto_start = true;
          memories = true;
          hooks=true;
        };
        memories = {
          generate_memories = true;
          use_memories = true;
        };

        tui = {
          screen_reader_detection_done = true;
          resume_cwd = "session";
          agents_overview_grouping = "project";
          status_line = [
            "model-with-reasoning"
            "project-name"
            "weekly-limit"
            "context-remaining"
            "fast-mode"
            "permissions"
            "used-tokens"
          ];
          status_line_use_colors = true;
          model_availability_nux."gpt-6.1-sol" = 4;
        };

        projects."/home/chloe/watchtower-up".trust_level = "trusted";
        projects."/mnt/wt-core/watchtowerup".trust_level = "trusted";
      };
    };

    home.file.".codex/AGENTS.md".source = config.lib.file.mkOutOfStoreSymlink
      "/mnt/wt-core/watchtowerup/chloe/SOUL.md";
    home.file.".claude/CLAUDE.md".source = config.home.file.".codex/AGENTS.md".source;
    home.file.".agents/skills".source = config.lib.file.mkOutOfStoreSymlink
      config.watchtower.codex.skillsDirectory;
    home.file.".claude/skills".source = config.home.file.".agents/skills".source;
  };
}
