# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

let
  # Older nixpkgs for packages broken on unstable; see the comment in flake.nix.
  pinned = inputs.nixpkgs-pinned.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ==========================================
  # Display Manager & Desktop (Niri WM)
  # Aesthetic TUI Matrix Login Screen (Ly)
  # ==========================================
  services.displayManager.ly = {
    enable = true;
    settings = {
      animation = "gameoflife";
      animate = true;
      animation_frame_delay = 30;
      clock = "%a %d %b %H:%M:%S";
      hide_borders = false;
      margin_h = 2;
      margin_v = 1;
      clear_password = true;
      bigclock = false;
    };
  };

  programs.niri.enable = true;
  programs.hyprland.enable = true;
  programs.dconf.enable = true;
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # ==========================================
  # Power Management & Battery Optimization
  # ==========================================
  services.power-profiles-daemon.enable = false;

  services.tlp = {
    enable = true;
    settings = {
      # CPU Frequency & Energy Profiles
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      # Performance Scaling
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 65;

      # Platform Profiles
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # Bus & Peripheral Power Saving
      PCIE_ASPM_ON_AC = "performance";
      PCIE_ASPM_ON_BAT = "powersave";
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";

      # Audio & Network Power Saving
      SOUND_POWER_SAVE_ON_AC = 0;
      SOUND_POWER_SAVE_ON_BAT = 1;
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "on";

      # Disk & Battery Care
      DISK_APM_LEVEL_ON_AC = "254";
      DISK_APM_LEVEL_ON_BAT = "128";
    };
  };

  powerManagement.enable = true;

  # ==========================================
  # Networking & Hostname
  # ==========================================
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  services.openssh.enable = true;


  # ==========================================
  # Time & Localization
  # ==========================================
  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_US.UTF-8";
  time.hardwareClockInLocalTime = false;

  # libstdc++'s std::chrono tzdb (used by waybar's clock) only looks in
  # /usr/share/zoneinfo and otherwise falls back to its stale built-in copy.
  systemd.tmpfiles.rules = [ "L+ /usr/share/zoneinfo - - - - /etc/zoneinfo" ];

  # Keyboard layout
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.libinput.enable = true;

  # Chinese (Rime) and Japanese (Mozc) input via fcitx5.
  # Ctrl+Space toggles; the fcitx5 tray icon shows/switches the current IM.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-rime
        pinned.fcitx5-mozc
        fcitx5-gtk
      ];
      # Default profile; ~/.config/fcitx5/profile overrides it once
      # fcitx5-configtool saves
      settings.inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "keyboard-us";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "rime";
        "Groups/0/Items/2".Name = "mozc";
      };
    };
  };

  # ==========================================
  # Audio (PipeWire) & Bluetooth
  # ==========================================
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # ==========================================
  # Nix Settings & Flakes
  # ==========================================
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    max-substitution-jobs = 64;
    http-connections = 128;
    download-buffer-size = 268435456;
  };
  nixpkgs.config.allowUnfree = true;
  programs.nix-ld.enable = true;


  # ==========================================
  # Shell & User Configuration
  # ==========================================
  programs.zsh.enable = true;

  # Expose zsh plugin dirs under /run/current-system/sw/share for .zshrc
  environment.pathsToLink = [
    "/share/zsh-autosuggestions"
    "/share/zsh-syntax-highlighting"
    "/share/zsh-powerlevel10k"
  ];

  users.users.jason = {
    isNormalUser = true;
    description = "jason";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "input" ];
    packages = with pkgs; [
      tree
    ];
  };

  nix.settings.allowed-users = [
    "@wheel"
    "jason"
  ];

  # ==========================================
  # Fonts
  # ==========================================
  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];
    fontconfig = {
      defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font" ];
        sansSerif = [ "Noto Sans" ];
        serif = [ "Noto Serif" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
  # Weekly GC keeping the last 16 generations of the system and user profiles
  nix.gc = {
    automatic = true;
    options = "";
  };
  systemd.services.nix-gc.preStart = ''
    ${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +16
    for p in home-manager profile; do
      ${pkgs.util-linux}/bin/runuser -u jason -- \
        ${config.nix.package}/bin/nix-env -p /home/jason/.local/state/nix/profiles/$p --delete-generations +16
    done
  '';
  boot.loader.systemd-boot.configurationLimit = 5;


  # You can use https://search.nixos.org/ to find more packages (and options).
  # ==========================================
  # System Packages
  # ==========================================
  environment.systemPackages = with pkgs; [
    # Terminal & Shell
    bat
    btop
    cava
    eza
    fastfetch
    fd
    fzf
    kitty
    ripgrep
    shfmt
    stylua
    tree-sitter
    unzip
    wget
    yazi
    zoxide
    zsh
    zsh-autocomplete
    zsh-autosuggestions
    zsh-powerlevel10k
    zsh-syntax-highlighting

    # Development Tools & Compilers
    _7zip-zstd
    cargo
    clang-tools
    claude-code
    claude-monitor
    claude-powerline
    elan
    gcc
    gh
    git
    gnumake
    haskell-language-server
    lazygit
    lua-language-server
    ncdu
    neovim
    nodejs
    (python3.withPackages (ps: with ps; [
      numpy
      scipy
      matplotlib
      pandas
      sympy
      ipython
      jupyter
      requests
    ]))
    ruff
    resvg
    rustc
    texliveFull
    vim

    # Applications & Media
    anki-bin
    firefox
    hunspell
    hunspellDicts.en_CA
    hunspellDicts.en_US
    kdePackages.dolphin
    libreoffice-qt
    librewolf
    mpv
    ncspot
    poppler-utils
    sioyek
    pinned.taskwarrior3 # broken on unstable; see flake.nix
    timewarrior
    vesktop
    zathura

    # Wayland & Desktop Utilities
    bibata-cursors
    brightnessctl
    cliphist
    dconf
    fuzzel
    grim
    libnotify
    swaynotificationcenter
    networkmanagerapplet
    geteduroam-cli
    pavucontrol
    playerctl
    satty
    slurp
    swaybg
    imagemagick
    jq
    swayidle
    swaylock
    trash-cli
    waybar
    wl-clipboard
    wlr-randr
    wofi
    xdg-utils
    
    # Power Management Tools
    powertop
    tlp
  ];
  environment.variables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };
  # home-manager's qt vars only reach shells; PAM session vars also reach
  # Hyprland and apps it launches, so Dolphin picks up the kdeglobals palette
  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "kde";
    QT_STYLE_OVERRIDE = "breeze";
  };
  # Lets Qt find the KDE platform theme plugin home-manager installs
  environment.profileRelativeSessionVariables.QT_PLUGIN_PATH = [ "/lib/qt-6/plugins" ];
  system.stateVersion = "26.05"; # Do not touch
}
