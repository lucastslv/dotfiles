{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    emacs-pgtk
    rust-analyzer
    nodejs
    claude-code
    direnv
    nix-direnv
    quartus-prime-lite
    bison
    texliveFull
  ];

  programs.direnv.enable           = true;
  programs.direnv.nix-direnv.enable = true;

  services.emacs = {
    enable  = true;
    package = pkgs.emacs-pgtk;
  };

  services.postgresql = {
    enable           = true;
    package          = pkgs.postgresql_16;
    ensureDatabases  = [ "labbd" ];
    authentication   = pkgs.lib.mkOverride 10 ''
      local all all trust
    '';
  };

  programs.bash.shellInit = ''
    export PATH="$HOME/.npm-global/bin:$PATH"
  '';
}
