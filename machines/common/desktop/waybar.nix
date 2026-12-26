{ config, pkgs, lib, ... }:

let
  icon = glyph: "<span font_family='Font Awesome 7 Free Solid'>${glyph}</span>";

  tailscaleHosts = [ "watchtower" "wt-devbox" "wt-devbox-gpu" "wt-server" ];
  tailscaleStatus = pkgs.writeShellScript "waybar-tailscale-status" ''
    if ! status="$(${pkgs.coreutils}/bin/timeout 2s ${pkgs.tailscale}/bin/tailscale status --json 2>/dev/null)" ||
      ! nodes="$(${pkgs.jq}/bin/jq -ce '
        select(.BackendState == "Running")
        | ([.Self | select(. != null) | . + {local: true}]
           + [.Peer[]? | . + {local: false}]) as $peers
        | ${builtins.toJSON tailscaleHosts}
        | map(. as $name
          | (first($peers[] | select((.DNSName // "" | split(".")[0]) == $name))
             // first($peers[] | select(.HostName == $name)) // null) as $peer
          | {name: $name, present: ($peer != null), local: ($peer.local == true),
             online: ($peer.local == true or $peer.Online == true), ip: $peer.TailscaleIPs[0]})
      ' <<< "$status" 2>/dev/null)"; then
      echo '{"text":"Tailscale ?/${toString (builtins.length tailscaleHosts)}","class":"unknown","tooltip":"Tailscale indisponível"}'
      exit 0
    fi

    watchtower_ip="$(${pkgs.jq}/bin/jq -r '.[] | select(.name == "watchtower" and (.local | not)) | .ip // empty' <<< "$nodes")"
    ping_result=""
    if [ -n "$watchtower_ip" ]; then
      # Uma resposta via DERP também confirma conectividade.
      if ${pkgs.coreutils}/bin/timeout 3s ${pkgs.tailscale}/bin/tailscale ping \
        --c 2 --timeout 1s --until-direct=false "$watchtower_ip" >/dev/null 2>&1; then
        ping_result="respondeu"
      else
        ping_result="sem resposta"
      fi
    fi

    ${pkgs.jq}/bin/jq -c --arg ping "$ping_result" '
      length as $total
      | (map(select(.online == true)) | length) as $online
      | {
          text: "Tailscale \($online)/\($total)",
          class: (if $online == 0 then "offline"
                  elif $online == $total and $ping != "sem resposta" then "online"
                  else "partial" end),
          tooltip: (map(
            (if .online == true then "<span foreground=\"#a6d189\">●</span> \(.name) · online"
             elif .present then "<span foreground=\"#a5adce\">●</span> \(.name) · offline"
             else "<span foreground=\"#e5c890\">●</span> \(.name) · ausente" end)
            + (if .ip then " · \(.ip | @html)" else "" end)
            + (if .local then " · esta máquina" else "" end)
            + (if .name == "watchtower" and $ping != "" then " · ping: \($ping)" else "" end)
          ) | join("\n"))
        }
    ' <<< "$nodes"
  '';
in
{
  home.packages = [ pkgs.dejavu_fonts pkgs.font-awesome ];
  fonts.fontconfig.enable = true;

  programs.waybar = {
    enable = true;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 34;
      spacing = 6;

      modules-left = [ "sway/workspaces" ];
      modules-center = [ "mpris" ];
     mpris = {
  format = "{status_icon} {title} — {artist}";
  "format-paused" = "{status_icon} {title} — {artist}";

  "status-icons" = {
    playing = "♫";
    paused = "⏸";
    stopped = "⏹";
  };

  "max-length" = 45;
  "hide-on-paused" = false;

  "ignored-players" = [ "firefox" ];
};

      modules-right = [
        "custom/voxtype"
        "custom/tailscale"
        "cpu"
        "memory"
        "pulseaudio"
        "power-profiles-daemon"
        "battery"
        "tray"
        "clock#date"
        "clock#time"
      ];

      "sway/workspaces" = {
        disable-scroll = true;
        all-outputs = true;
      };

      "sway/window".max-length = 40;

      "custom/voxtype" = {
        exec = "${lib.getExe config.services.voxtype.package} status --follow --format json";
        return-type = "json";
        format = "{icon}";
        format-icons = {
          idle = "${icon ""} Pronto";
          recording = "${icon ""} Gravando";
          transcribing = "${icon ""} Transcrevendo";
          stopped = "${icon ""} Parado";
        };
      };

      "custom/tailscale" = {
        exec = tailscaleStatus;
        return-type = "json";
        interval = 5;
      };

      cpu = {
        format = "${icon ""} {usage}%";
        interval = 5;
      };

      memory = {
        format = "${icon ""} {percentage}%";
        interval = 10;
      };

      pulseaudio = {
        format = "${icon "{icon}"} {volume}%  {format_source}";
        format-muted = "${icon ""} Mute  {format_source}";
        format-source = icon "";
        format-source-muted = "<span foreground='#e78284'>${icon ""}</span>";
        format-icons.default = [
          ""
          ""
          ""
        ];
        scroll-step = 5;
        on-click = "${pkgs.pavucontrol}/bin/pavucontrol";
      };

      "power-profiles-daemon" = {
        format = icon "{icon}";
        tooltip-format = "Perfil de energia: {profile}";
        format-icons = {
          "power-saver" = "";
          balanced = "";
          performance = "";
        };
      };

      battery = {
        format = "${icon "{icon}"} {capacity}%";
        format-charging = "${icon " {icon}"} {capacity}%";
        format-plugged = "${icon " {icon}"} {capacity}%";
        format-full = "";
        format-icons = [
          ""
          ""
          ""
          ""
          ""
        ];
        interval = 5;
        tooltip-format = "{timeTo}";
      };

      tray.spacing = 8;

      "clock#date" = {
        format = "${icon ""} {0:%d/%m/%Y}";
        tooltip-format = "{:%A, %d de %B de %Y}";
        on-click = "gnome-calendar";
      };

      "clock#time" = {
        format = "${icon ""} {0:%H:%M}";
        tooltip = false;
        on-click = "gnome-calendar";
      };
    };

    style = ''
      /* Catppuccin Frappé */
      @define-color base #303446;
      @define-color text #c6d0f5;
      @define-color subtext0 #a5adce;
      @define-color surface1 #51576d;
      @define-color blue #8caaee;
      @define-color mauve #ca9ee6;
      @define-color peach #ef9f76;
      @define-color green #a6d189;
      @define-color red #e78284;
      @define-color yellow #e5c890;

      * {
        font-family: "DejaVu Sans", sans-serif;
        font-size: 12px;
        border: none;
      }

      window#waybar {
        background-color: @base;
        color: @text;
        border-bottom: 1px solid @surface1;
      }

      #workspaces button {
        padding: 0 8px;
        background-color: transparent;
        color: @subtext0;
      }

      #workspaces button.active,
      #workspaces button.focused {
        background-color: @blue;
        color: @base;
      }

      #window { color: @subtext0; }

      #window, #cpu, #memory, #pulseaudio,
      #power-profiles-daemon, #battery, #tray,
      #clock, #custom-tailscale, #custom-voxtype {
        padding: 0 7px;
      }

      #cpu { color: @blue; }
      #memory { color: @mauve; }
      #pulseaudio { color: @peach; }

      #battery { color: @green; }
      #battery.charging { color: @yellow; }
      #battery.plugged { color: @blue; }
      #battery.full {
       padding: 0;
       margin: 0;
      }

      #power-profiles-daemon.power-saver { color: @green; }
      #power-profiles-daemon.balanced { color: @blue; }
      #power-profiles-daemon.performance { color: @peach; }

      #clock { color: @text; }
      #clock.time {
        border-left: 1px solid @surface1;
        margin-left: 5px;
        padding-left: 12px;
      }

      #custom-tailscale.online { color: @green; }
      #custom-tailscale.offline { color: @red; }
      #custom-tailscale.partial, #custom-tailscale.unknown { color: @yellow; }

      #custom-voxtype.idle { color: @green; }
      #custom-voxtype.recording { color: @red; }
      #custom-voxtype.transcribing { color: @yellow; }
      #custom-voxtype.stopped { color: @subtext0; }
    '';
  };

  wayland.windowManager.sway.config = {
    bars = lib.mkForce [ ];
    startup = [
      { command = "${pkgs.waybar}/bin/waybar"; }
    ];
  };
}
