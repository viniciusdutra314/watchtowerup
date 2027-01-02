# First-boot setup shared by the Incus containers: the vinicius user and a Home Manager profile.
# Sandboxes use the wt-devbox profile, so they have the usual commands at hand.
{
  profile ? "wt-devbox",
  flake ? "github:viniciusdutra314/watchtowerup",
  # Shell command, run as vinicius, that applies the profile.
  bootstrap ? "nix run ${flake}#home-manager -- switch --flake ${flake}#vinicius@${profile}",
  # Commands that run as root before the bootstrap.
  setup ? [ ],
  # Other cloud-init options.
  extra ? { },
}:
"#cloud-config\n"
+ builtins.toJSON ({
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
  runcmd = setup ++ [
    [ "systemctl" "enable" "--now" "nix-daemon.socket" "sshd.service" "tailscaled.service" ]
    [ "runuser" "-l" "vinicius" "-s" "/bin/bash" "-c" bootstrap ]
  ];
} // extra)
