{ pkgs, ... }:

{
  services.xserver.xkb = {
    layout  = "us";
    variant = "mac";
    options = "ctrl:swapcaps";
  };

  programs.niri.enable   = true;
  programs.waybar.enable = true;

  xdg.portal.enable       = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri";
      user    = "greeter";
    };
  };

  programs.thunar.enable  = true;
  programs.xfconf.enable  = true;
  services.gvfs.enable    = true;
  services.tumbler.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  services.pipewire = {
    enable            = true;
    alsa.enable       = true;
    alsa.support32Bit = true;
    pulse.enable      = true;
    wireplumber.enable = true;
  };

  environment.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE  = "24";
    GDK_BACKEND   = "wayland";
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    firefox
    alacritty
    adwaita-icon-theme
    networkmanagerapplet
    brightnessctl
    swaybg
    fuzzel
    kanshi
  ];
}
