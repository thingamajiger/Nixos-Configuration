{ config, pkgs, lib, inputs, isLaptop, ... }:

{
  imports = [
    inputs.zen-browser.homeModules.twilight
  ];

  home.sessionPath = [
    ".local/bin"
  ];

  home.username = "tmajig";
  home.homeDirectory = "/home/tmajig";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    fastfetch
    btop
    cava
    rofi-power-menu
    udiskie
    udisks
  ];

  programs.git.enable = true;

  programs.lutris = {
    enable = true;
    protonPackages = with pkgs; [
      proton-ge-bin
    ];
    defaultWinePackage = pkgs.proton-ge-bin;
  };


  programs.bash = {
    enable = true;

    shellAliases = {
      mconf = "sudo nano /etc/nixos/main.nix";
      nconf = if isLaptop then "sudo nano /etc/nixos/hosts/thinkpad/configuration.nix" else "sudo nano /etc/nixos/hosts/desktop/configuration.nix";
      rebuild = if isLaptop then "sudo nixos-rebuild switch --flake /etc/nixos#thinkpad" else "sudo nixos-rebuild switch --flake /etc/nixos#desktop";
    };
            initExtra = ''
      export PATH="$HOME/.local/bin:$PATH"

      if [ -f "$HOME/.config/rice-aliases" ]; then
        source "$HOME/.config/rice-aliases"
      fi
    '';
    };

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

  home.file.".local/bin/waybar-volume-watch" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      wpctl subscribe | while read -r _; do
        pkill -RTMIN+8 waybar
      done
    '';
  };

  systemd.user.services.waybar-volume-watch = {
    Unit = {
      Description = "Waybar volume change watcher";
      After = [ "pipewire.service" "wireplumber.service" ];
    };

    Service = {
      ExecStart = "%h/.local/bin/waybar-volume-watch";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
