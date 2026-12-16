{ config, lib, pkgs, ... }:

let
  cfg = config.myModules.nixos.features.desktop.wayland;
in
{
  options.myModules.nixos.features.desktop.wayland = {
    enable = lib.mkEnableOption "common Wayland desktop environment settings";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      wayland
      xwayland
      wl-clipboard
    ];

    environment.sessionVariables = {
      # Force GTK to use Wayland
      GDK_BACKEND = "wayland";
      # Make GTK applications use XDG portals for native dialogs
      GTK_USE_PORTAL = "1";
      # needs qt5.qtwayland in systemPackages
      QT_QPA_PLATFORM = "wayland";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      SDL_VIDEODRIVER = "wayland";
      MOZ_ENABLE_WAYLAND = "1";
      _JAVA_AWT_WM_NONREPARENTING = "1";
      XDG_SESSION_TYPE = "wayland";
    };
  };
}
