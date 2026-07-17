{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    emacs-pgtk
    vscode
    rust-analyzer
    python3
    uv
    ruff
    pyright
    nodejs
    direnv
    nix-direnv
    bison
    flex
    texliveFull
  ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      bzip2
      expat
      libffi
      libuuid
      ncurses
      openssl
      readline
      sqlite
      stdenv.cc.cc
      tk
      xz
      zlib
    ];
  };

  programs.direnv.enable           = true;
  programs.direnv.nix-direnv.enable = true;

  services.emacs = {
    enable  = true;
    package = pkgs.emacs-pgtk;
  };

  services.postgresql = {
    enable           = false;
    package          = pkgs.postgresql_16;
    ensureDatabases  = [ "labbd" ];
    authentication   = pkgs.lib.mkOverride 10 ''
      local all all trust
    '';
  };

  virtualisation.docker = {
    enable = true;
    package = pkgs.docker_29;
  };

  users.users.lucas-x86.extraGroups = [ "docker" ];

  programs.bash.shellInit = ''
    export PATH="$HOME/.npm-global/bin:$PATH"
  '';
}
