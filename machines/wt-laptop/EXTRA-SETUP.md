- Set Zsh as the default shell.
- Install Tailscale.
- Copy the SSH public key to the remote hosts listed in the SSH configuration.
- Install GNOME Disks to unlock LUKS-encrypted drives.
- Create a 32 GB swap file to reduce the risk of running out of memory.
  On Btrfs, use a dedicated subvolume and exclude it from snapshots.
- Install the NVIDIA GPU driver.
- Install Docker and add your user account to the `docker` group.
- Install Incus, preferably without the web UI.
  Enable its service and add your user account to the `incus-admin` group.
- Install the NVIDIA Container Toolkit, which `wt-devbox-gpu` needs for `nvidia.runtime`.
- After applying the Home Manager profile, run `watchtower-incus-apply` to create
  the `wt-devbox-gpu` and `wt-sandbox` containers.
- Install Juliaup.
- Install Bluetooth support if missing