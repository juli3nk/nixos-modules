{ config, lib, pkgs, ... }:

{
  # Common Wayland environment variables and packages
  desktop.wayland.enable = lib.mkDefault true;

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      swayidle
      swaylock
      dex
      glib
    ];
  };

  # Allow swaylock to unlock
  security.pam.services.swaylock = {};
}
