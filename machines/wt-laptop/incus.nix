{ pkgs, ... }:
let
  cloudConfig = import ../common/incus-cloud-config.nix;

  root = { type = "disk"; path = "/"; pool = "default"; };
  eth0 = { type = "nic"; network = "incusbr0"; };

  # Same path on the host and in the container; shift keeps vinicius as the owner.
  mount = path: { type = "disk"; source = path; inherit path; shift = "true"; };

  # No host directories and no GPU.
  wt-sandbox = {
    name = "wt-sandbox";
    config."cloud-init.user-data" = cloudConfig { };
    devices = { inherit root eth0; };
  };

  wt-devbox-gpu = {
    name = "wt-devbox-gpu";
    config = {
      "cloud-init.user-data" = cloudConfig {
        profile = "wt-devbox-gpu";
        # Incus creates the home as root when it mounts directories there.
        setup = [ [ "chown" "vinicius:vinicius" "/home/vinicius" ] ];
      };
      "security.nesting" = "true"; # needed by bwrap, Claude Code's sandbox
      "nvidia.runtime" = "true"; # exposes the host's NVIDIA libraries
    };
    devices = {
      inherit root eth0;
      coding = mount "/home/vinicius/coding";
      probe = mount "/home/vinicius/probe";
      gpu = { type = "gpu"; vendorid = "10de"; }; # NVIDIA only, not the Intel iGPU
    };
  };

  # JSON is valid YAML, the format Incus expects.
  preseed = pkgs.writeText "incus-preseed.json" (builtins.toJSON {
    # Lives inside /var/lib/incus. The containers are disposable, so it has no backups.
    storage_pools = [ { name = "default"; driver = "dir"; } ];
    networks = [ { name = "incusbr0"; type = "bridge"; } ];
    profiles = [ wt-sandbox wt-devbox-gpu ];
  });
in
{
  home.packages = [
    (pkgs.writeShellScriptBin "watchtower-incus-apply" ''
      set -e
      mkdir -p /home/vinicius/coding /home/vinicius/probe
      incus admin init --preseed < ${preseed}

      for name in wt-sandbox wt-devbox-gpu; do
        incus info "$name" >/dev/null 2>&1 ||
          incus launch images:fedora/45/cloud "$name" --profile "$name"
      done
    '')
  ];
}
