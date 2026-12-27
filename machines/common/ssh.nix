
{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = 
      let 
        DefaultIdentityFile="~/.ssh/id_ed25519"; 
      in
      {     
      wt-unlock = {
        HostName = "192.168.0.100";
        User = "root";
        Port = 2222;
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
      wt-server = {
        HostName = "wt-server";
        User = "vinicius";
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
      wt-laptop = {
        HostName = "wt-laptop";
        User = "vinicius";
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
      wt-devbox = {
        HostName = "wt-devbox";
        User = "vinicius";
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
      wt-devbox-gpu = {
        HostName = "wt-devbox-gpu";
        User = "vinicius";
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
      wt-kindle={
        HostName="192.168.0.113";
        User="root";
        IdentityFile = DefaultIdentityFile;
        IdentitiesOnly = true;
      };
    };
  };
}
