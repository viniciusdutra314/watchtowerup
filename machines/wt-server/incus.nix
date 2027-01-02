{ config, ... }:
let
  httpsPort = 8443;
  coreMount = "/mnt/wt-core";
  checkoutPath = "${coreMount}/watchtowerup";
  poolName = "default";
  bridgeName = "incusbr0";
  containerName = "wt-devbox";
  artifactsUid = 1000;
  artifactsGid = config.users.groups.users.gid;
  cloudConfig = {
    users = [
      {
        name = "vinicius";
        uid = 1000;
        groups = [ "wheel" ];
        shell = "/bin/zsh";
        sudo = "ALL=(ALL) NOPASSWD:ALL";
      }
    ];
    packages = [
      "nix"
      "nix-daemon"
      "openssh-server"
      "tailscale"
      "zsh"
      "openssl3-libs"
    ];
    runcmd = [
      [ "systemctl" "enable" "--now" "nix-daemon.socket" "sshd.service" "tailscaled.service" ]
      [ "runuser" "-l" "vinicius" "-s" "/bin/bash" "-c" "nix run ${checkoutPath}#bootstrap" ]
    ];
  };
in
{
  security.apparmor.enable = true;

  virtualisation.incus = {
    enable = true;
    ui.enable = true;
    preseed = {
      config."core.https_address" = ":${toString httpsPort}";

      storage_pools = [
        {
          name = poolName;
          driver = "btrfs";
          config.source = "${coreMount}/@incus";
        }
      ];

      networks = [
        {
          name = bridgeName;
          type = "bridge";
          config = {
            "ipv4.address" = "10.100.0.1/24";
            "ipv4.dhcp" = "true";
            "ipv4.nat" = "true";
            "ipv6.address" = "none";
          };
        }
      ];

      profiles = [
        {
          name = "default";
          config = {
            # bwrap (Claude Code's sandbox) can only mount /proc if Incus exposes an unmasked one.
            "security.nesting" = "true";
            "raw.idmap" = ''
              uid ${toString artifactsUid} 1000
              gid ${toString artifactsGid} 1000
            '';
            # JSON is valid YAML.
            "cloud-init.user-data" = "#cloud-config\n${builtins.toJSON cloudConfig}";
          };
          devices = {
            root = {
              type = "disk";
              path = "/";
              pool = poolName;
            };
            eth0 = {
              type = "nic";
              name = "eth0";
              network = bridgeName;
            };
            watchtowerup = {
              type = "disk";
              source = checkoutPath;
              path = checkoutPath;
              shift = "false";
              readonly = "false";
            };
            artifacts = {
              type = "disk";
              source = "${coreMount}/@artifacts";
              path = "${coreMount}/@artifacts";
              readonly="false";
              shift = "false";
            };
          };
        }
      ];
    };
  };
  users.users.vinicius.extraGroups = [ "incus-admin" ];

  # newuidmap/newgidmap only accept the raw.idmap entries above if root owns these IDs.
  users.users.root = {
    subUidRanges = [
      {
        startUid = artifactsUid;
        count = 1;
      }
    ];
    subGidRanges = [
      {
        startGid = artifactsGid;
        count = 1;
      }
    ];
  };

  networking.nftables.enable = true;
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ httpsPort ];
  networking.networkmanager.unmanaged = [ "interface-name:${bridgeName}" ];
  networking.firewall.interfaces.${bridgeName} = {
    allowedTCPPorts = [
      53
      67
    ];
    allowedUDPPorts = [
      53
      67
    ];
  };
  systemd.services.incus.unitConfig.RequiresMountsFor = [ coreMount ];
  systemd.services.incus-preseed.unitConfig.RequiresMountsFor = [ coreMount ];

  # Preseed cannot declare instances; the settings live in the default profile above.
  systemd.services.incus-devbox = {
    description = "Create the ${containerName} Incus container if missing";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    requires = [ "incus-preseed.service" ];
    after = [
      "incus-preseed.service"
      "network-online.target"
    ];
    path = [ config.virtualisation.incus.clientPackage ];
    environment.HOME = "/root";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      if ! incus info ${containerName} >/dev/null; then
        incus launch images:fedora/45/cloud ${containerName}
      fi
    '';
  };
}
