{ ... }:

{
  home.file.".config/hypr".source = ./hypr;
  home.file.".config/kitty".source = ./kitty;
  home.file.".config/rofi".source = ./rofi;
  home.file.".config/waybar".source = ./waybar;
  home.file.".config/dunst".source = ./dunst;
  home.file.".config/gtk-3.0".source = ./gtk-3.0;
  home.file.".config/gtk-4.0".source = ./gtk-4.0;

  programs.bash.shellAliases = {
  hconf = "sudo nano /etc/nixos/rices/frutiger-aero/hypr/hyprland.lua";
  kconf = "sudo nano /etc/nixos/rices/frutiger-aero/kitty/kitty.conf";
  rconf = "sudo nano /etc/nixos/rices/frutiger-aero/rofi/config.rasi";
  wconf = "sudo nano /etc/nixos/rices/frutiger-aero/waybar/style.css";
  dconf = "sudo nano /etc/nixos/rices/frutiger-aero/dunst/dunstrc";
  gconf = "sudo nano /etc/nixos/rices/frutiger-aero/gtk-3.0/settings.ini";
  };
}
