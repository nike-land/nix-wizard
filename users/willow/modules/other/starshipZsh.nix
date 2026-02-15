{
  pkgs,
  config,
  ...
}: {
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    shellAliases = {
      ugaVPN = "sudo openconnect --protocol=anyconnect remote.uga.edu";
    };
    envExtra = ''
      eval "$(starship init zsh)"
    '';
  };
}
