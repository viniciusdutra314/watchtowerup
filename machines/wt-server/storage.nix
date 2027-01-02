{ WT-LAPTOP-NFS-HOST, pkgs, ... }:
let
  containersSubvolume = "/mnt/wt-core/@containers";
  backupMount = "/mnt/wt-backup";
  backupMapping = "watchtower-backup";
  backupDevice = "/dev/mapper/${backupMapping}";
in
{
  environment.etc."crypttab".text = ''
    watchtower-personal UUID=d7210228-d2d7-4e2f-bb64-ce360035fd49 /var/lib/watchtower/keys/personal.key luks,nofail,headless
    watchtower-core UUID=8d79280b-06d8-4006-9540-325ccf44ae89 /var/lib/watchtower/keys/core-key luks,nofail,headless
    ${backupMapping} UUID=d61995bb-a2fe-44fb-b426-61f61f6ee44d /var/lib/watchtower/keys/backup.key luks,nofail,headless
  '';
  fileSystems = {
    "/mnt/wt-core" = {
      device = "/dev/mapper/watchtower-core";
      fsType = "btrfs";
      options = [
        "nofail"
      ];
    };
    "/mnt/wt-library" = {
      device = "UUID=111c2127-50c6-4005-a541-e2441d7c2cba";
      fsType = "xfs";
      options = [
        "nofail"
      ];
    };
    "/mnt/wt-personal" = {
      device = "/dev/mapper/watchtower-personal";
      fsType = "btrfs";
      options = [
        "nofail"
      ];
    };
    "${backupMount}" = {
      device = backupDevice;
      fsType = "auto";
      options = [ "nofail" ];
    };
  };


  services.snapper = {
    configs.containers = {
      SUBVOLUME = containersSubvolume;
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = 0;
      TIMELINE_LIMIT_DAILY = 7;
      TIMELINE_LIMIT_WEEKLY = 4;
      TIMELINE_LIMIT_MONTHLY = 12;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };

  # Snapshot once per boot, while nothing is writing to the subvolume yet.
  systemd.timers.snapper-timeline.enable = false;
  systemd.services.snapper-timeline = {
    wantedBy = [ "multi-user.target" ];
    before = [
      "docker.service"
      "incus.service"
      "nfs-server.service"
    ];
    # Keep nixos-rebuild switch from taking snapshots with the containers running.
    restartIfChanged = false;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "2min"; # oneshot units otherwise never time out, which would block Docker
    };
    unitConfig.RequiresMountsFor = [ containersSubvolume ];
    path = [ pkgs.btrfs-progs ];
    preStart = ''
      btrfs subvolume show ${containersSubvolume} >/dev/null
      snapshots=${containersSubvolume}/.snapshots
      if [ ! -e "$snapshots" ]; then
        umask 0077
        btrfs subvolume create "$snapshots"
      fi
      btrfs subvolume show "$snapshots" >/dev/null
    '';
  };

  systemd.services.snapper-cleanup.unitConfig.RequiresMountsFor = [ containersSubvolume ];

  systemd.services.nfs-server = {
    after = [ "tailscaled.service" ];
    unitConfig.WantsMountsFor = [
      "/mnt/wt-core"
      "/mnt/wt-library"
      "/mnt/wt-personal"
      "/mnt/wt-backup"
    ];
  };

  services.nfs.server = {
    enable = true;
    exports = ''
      /mnt/wt-core    ${WT-LAPTOP-NFS-HOST}(rw,sync,root_squash,no_subtree_check,mp,fsid=101)
      /mnt/wt-library ${WT-LAPTOP-NFS-HOST}(rw,sync,root_squash,no_subtree_check,mp,fsid=102)
      /mnt/wt-personal ${WT-LAPTOP-NFS-HOST}(rw,sync,root_squash,no_subtree_check,mp,fsid=103)
      ${backupMount}  ${WT-LAPTOP-NFS-HOST}(rw,sync,root_squash,no_subtree_check,mp,fsid=104)
    '';
  };
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2049 ];

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 32 * 1024; # 32 GiB
    }
  ];
  boot.zswap.enable = true;
}
