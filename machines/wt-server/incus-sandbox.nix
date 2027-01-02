{ config, ... }:
let
  name = "wt-sandbox";
  bridge = "incussandbox0";
in
{
  virtualisation.incus.preseed = {
    networks = [
      {
        name = bridge;
        type = "bridge";
        config = {
          "ipv4.address" = "10.100.1.1/24";
          "ipv4.nat" = "true";
          "ipv6.address" = "none";
        };
      }
    ];

    # Replaces the default profile, which mounts host directories.
    profiles = [
      {
        inherit name;
        config = {
          "security.privileged" = "false";
          "security.nesting" = "false";
          "limits.cpu" = "4";
          "limits.memory" = "50%";
          # Root logs in without credentials; the nftables rules below control who can connect.
          "cloud-init.user-data" = import ../common/incus-cloud-config.nix {
            setup = [ [ "passwd" "-d" "root" ] ];
            extra = {
              # Editing this config makes cloud-init run again; keep the SSH host keys when it does.
              ssh_deletekeys = false;
              write_files = [
                {
                  path = "/etc/ssh/sshd_config.d/00-wt-sandbox.conf";
                  content = ''
                    PermitRootLogin yes
                    PasswordAuthentication yes
                    PermitEmptyPasswords yes
                  '';
                }
              ];
            };
          };
        };
        devices = {
          root = {
            type = "disk";
            path = "/";
            pool = "default";
            size = "128GB";
          };
          eth0 = {
            type = "nic";
            network = bridge;
            "ipv4.address" = "10.100.1.2";
            "security.ipv4_filtering" = "true";
            "security.ipv6_filtering" = "true";
          };
        };
      }
    ];
  };

  networking.networkmanager.unmanaged = [ "interface-name:${bridge}" ];
  networking.firewall.interfaces.${bridge} = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 67 ];
  };

  # The sandbox may only open connections to the internet and to the host's DNS and DHCP.
  # Only the host and its containers may open connections to the sandbox.
  networking.nftables.tables.${name} = {
    family = "inet";
    content = ''
      chain prerouting {
        type filter hook prerouting priority filter;
        iifname "${bridge}" ip daddr 10.100.1.1 meta l4proto { tcp, udp } th dport { 53, 67 } accept
        iifname "${bridge}" ip daddr { 10.0.0.0/8, 100.64.0.0/10, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16 } ct state new,invalid drop
        iifname { "enp3s0", "tailscale0" } ip daddr 10.100.1.0/24 ct state new,invalid drop
      }
    '';
  };

  systemd.services.incus-sandbox = {
    description = "Create the ${name} Incus container if missing";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    requires = [ "incus-preseed.service" ];
    after = [ "incus-preseed.service" "network-online.target" ];
    path = [ config.virtualisation.incus.clientPackage ];
    environment.HOME = "/root";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      if ! incus info ${name} >/dev/null; then
        incus launch images:fedora/45/cloud ${name} --profile ${name}
      fi
    '';
  };
}
