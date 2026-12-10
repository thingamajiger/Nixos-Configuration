{ config, lib, pkgs, inputs, ... }:

{
  # ==========================================================================
  # IMPORTS
  # ==========================================================================

  imports = [
    ./hardware-configuration.nix
    ../../SilentSDDM/nix/module.nix
    inputs.spicetify-nix.nixosModules.default
  ];


  # ==========================================================================
  # NIX
  # ==========================================================================

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  nix.optimise.automatic = true;

  # ==========================================================================
  # POWER MANAGEMENT
  # ==========================================================================

  boot.kernelParams = [
    "usbcore.autosuspend=-1"
  ];

  # ==========================================================================
  # BOOT
  # ==========================================================================

  # Stock kernel instead of Zen.
  # Better baseline for testing battery life.
  boot.kernelPackages = pkgs.linuxPackages;

  boot.initrd.kernelModules = [
    "nvme"
  ];

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
    theme = "/etc/nixos/HyperFluent-GRUB-Theme/nixos";
    configurationLimit = 10;
  };

  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 15;


  # ==========================================================================
  # NETWORKING
  # ==========================================================================

  networking.networkmanager.enable = true;

  hardware.bluetooth.enable = true;

  programs.captive-browser = {
    enable = true;
    interface = "wlp9s0";
  };

  networking.networkmanager.settings.connectivity = {
    enabled = true;
    uri = "http://connectivity-check.ubuntu.com/";
    interval = 30;
    response = "";
  };

  systemd.user.services.captive-portal-browser = {
  description = "Automatically open captive Wi-Fi portals";

  wantedBy = [ "graphical-session.target" ];

  serviceConfig.Restart = "always";

  script = ''
    was_portal=no

    while true; do
      state=$(${pkgs.networkmanager}/bin/nmcli networking connectivity)

      if [ "$state" = "portal" ] && [ "$was_portal" = "no" ]; then
        ${pkgs.qutebrowser}/bin/qutebrowser http://neverssl.com &
        was_portal=yes
      elif [ "$state" != "portal" ]; then
        was_portal=no
      fi

      sleep 10
    done
    '';
  };

  # ==========================================================================
  # POWER MANAGEMENT
  # ==========================================================================

  services.tlp = {
    enable = true;

    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "schedutil";
      CPU_SCALING_GOVERNOR_ON_BAT = "schedutil";
    };
  };

  # Battery/power information service.
  services.upower.enable = true;


  # ==========================================================================
  # DESKTOP
  # ==========================================================================

  services.xserver.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = false;
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
  };


  # ==========================================================================
  # DISPLAY MANAGER
  # ==========================================================================

  services.displayManager.sddm.enable = true;

  programs.silentSDDM = {
    enable = true;
    theme = "default";

    backgrounds = {
    abandoned = ../../SilentSDDM/backgrounds/abandoned.jpg;
  };

    settings = {
      LoginScreen = {
        background = "abandoned.jpg";
      };
    };
  };


  # ==========================================================================
  # USERS / SECURITY
  # ==========================================================================

  users.users.tmajig = {
    isNormalUser = true;
    description = "tmajig";

    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
      "cdrom"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
  security.polkit.enable = true;


  # ==========================================================================
  # SERVICES
  # ==========================================================================

  services.flatpak.enable = true;
  services.input-remapper.enable = true;
  services.udisks2.enable = true;
  time.timeZone = "America/Los_Angeles";

  # ==========================================================================
  # SYSTEMD
  # ==========================================================================

  systemd.user.services.nixos-fake-graphical-session = {
    wantedBy = [ "default.target" ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/systemctl --user start nixos-fake-graphical-session.target";
      RemainAfterExit = true;
    };
  };

  systemd.services.lid-close = {
    description = "Logout and low-power mode on laptop lid close";
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";

      ExecStart = "/run/current-system/sw/bin/bash -c 'while true; do if [ \"$(cat /proc/acpi/button/lid/LID0/state 2>/dev/null | awk \"{print \\$2}\")\" = \"closed\" ]; then /run/current-system/sw/bin/loginctl terminate-user tmajig; sleep 2; /run/current-system/sw/bin/systemctl suspend; fi; sleep 1; done'";

      Restart = "always";
    };
  };


  # ==========================================================================
  # FONTS
  # ==========================================================================

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    nerd-fonts.fira-code
    nerd-fonts.code-new-roman
    nerd-fonts.commit-mono
    terminus_font
    comic-mono
    comic-relief
  ];


  # ==========================================================================
  # PACKAGES
  # ==========================================================================

  environment.systemPackages = with pkgs; [
    xwayland
    waybar
    kitty
    rofi
    awww
    firefox
    thunar
    fastfetch
    vesktop
    pwvucontrol
    wev
    unzip
    dunst
    adwaita-icon-theme
    gnome-themes-extra
    libnotify
    nerd-fonts.jetbrains-mono
    git
    banana-cursor
    persepolis
    gparted
    btop
    cava
    bluetui
    obs-studio
    hyprshot
    wf-recorder
    vlc
    imv
    desktop-file-utils
    spicetify-cli
    bun
    picard
    strawberry
    input-remapper
    tumbler
    ffmpegthumbnailer
    libgsf
    kdePackages.kdenlive
    losslesscut-bin
    cdrtools
    dvdplusrwtools
    p7zip
    xarchiver
    yt-dlp
    curl
    gnused
    patch
    aria2
    botan3
    lunar-client
    eza
    fetch
    neovim
    swayosd
    nwg-look
    gnome-themes-extra
    adwaita-icon-theme
    gnumake
    cmake
    ninja
    hyprland
    nwg-dock-hyprland
    socat
    pulseaudio
    unrar
    stoat-desktop
    prismlauncher
    file-roller
    wiremix
    brightnessctl
    networkmanagerapplet
    flatpak
    powertop
    upower
    hyprpaper
    qutebrowser
    emacs
    mako
    niri
    walker
    fuzzel
    inputs.millennium.packages."${pkgs.system}".millennium-steam


    (pkgs.stdenv.mkDerivation {
      pname = "SilentSDDM";
      version = "1.0";

      src = ../../SilentSDDM;

      installPhase = ''
        mkdir -p $out/share/sddm/themes/SilentSDDM
        cp -r ./* $out/share/sddm/themes/SilentSDDM/
        cp -r ./.??* $out/share/sddm/themes/SilentSDDM/ 2>/dev/null || true
      '';
    })
  ];


  # ==========================================================================
  # GAMING
  # ==========================================================================

  programs.k3b.enable = true;

  programs.steam = {
    enable = true;
    package = pkgs.millennium-steam;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };


  # ==========================================================================
  # SPICETIFY
  # ==========================================================================

  programs.spicetify = {
    enable = true;

    theme = {
      name = "Hazy";
      src = ../../themes/Hazy;
    };
  };


  # ==========================================================================
  # CONSOLE
  # ==========================================================================

  console = {
    earlySetup = true;
    font = "${pkgs.terminus_font}/share/consolefonts/ter-120n.psf.gz";
    packages = with pkgs; [ terminus_font ];
    keyMap = "us";
  };


 # ==========================================================================
 # SATA SSD
 # ==========================================================================

  fileSystems."/mnt/ssd" = {
    device = "/dev/disk/by-uuid/2b2c400c-05bf-4cd8-a82f-2e342dbfeb22";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
    ];
  };


  # ==========================================================================
  # GARBAGE COLLECTION
  # ==========================================================================

  systemd.services.delete-old-generations = {
    description = "Delete old NixOS generations";

    serviceConfig = {
      Type = "oneshot";

      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.nix}/bin/nix-env --delete-generations +5 -p /nix/var/nix/profiles/system && ${pkgs.nix}/bin/nix-collect-garbage'";
    };
  };

  systemd.timers.delete-old-generations = {
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "hourly";
      Persistent = true;
    };
  };


  # ==========================================================================
  # SYSTEM VERSION
  # ==========================================================================

  system.stateVersion = "26.05";
}
