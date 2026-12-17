- Install Tailscale.
- Copy the SSH public key to the remote hosts listed in the SSH configuration.
- Install GNOME Disks to unlock LUKS-encrypted drives.
- Install Juliaup.
- Create a 32 GB swap file to reduce the risk of running out of memory.
  On Btrfs, use a dedicated subvolume and exclude it from snapshots.
- Set Zsh as the default shell.
- Install Docker and add your user account to the `docker` group.
- Install Incus, preferably without the web UI.
- Install the NVIDIA GPU driver.
