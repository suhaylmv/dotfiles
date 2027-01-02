{ pkgs, zen-browser, llm-agents, herdr-app, ... }:

{
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", DRIVER=="xhci_hcd", ATTR{power/wakeup}="disabled"
  '';

  security.polkit.enable = true;
  services.udisks2.enable = true;

  fileSystems."/mnt/shared" = {
    device = "/dev/disk/by-uuid/6A7C-DFD0";
    fsType = "exfat";
    options = [
      "noatime"
      "nofail"
      "uid=1000"
      "gid=100"
      "dmask=0022"
      "fmask=0133"
      "x-gvfs-show"   # show in the Nautilus sidebar
    ];
  };

  networking.hostName = "excalibur";
  networking.useDHCP = false;

  # Standalone iwd handles Wi-Fi + DHCP + DNS (required by impala; NetworkManager's
  # iwd backend registers its own netconfig agent and rejects impala's connections).
  networking.wireless.iwd = {
    enable = true;
    settings = {
      General.EnableNetworkConfiguration = true;
      Network.NameResolvingService = "systemd";
      Rank.BandModifier5GHz = 2.0;   # prefer 5 GHz when both bands are in range
    };
  };

  # systemd-networkd handles wired Ethernet and USB phone tethering only
  # (Wi-Fi stays unmanaged so it never races with iwd's DHCP); wait-online off
  # so boot never stalls offline.
  systemd.network = {
    enable = true;
    wait-online.enable = false;
    networks."20-wired" = {
      matchConfig.Name = "en* eth* usb*";
      networkConfig.DHCP = "yes";
    };
  };
  services.resolved.enable = true;

  # Bluetooth: runs the bluez daemon (bluetoothctl); bluetui is the TUI for it
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  services.logind.settings.Login.HandleLidSwitch = "ignore";

  time.timeZone = "Europe/Madrid";
  time.hardwareClockInLocalTime = true;
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  console = {
    font = "ter-v24n";
    packages = with pkgs; [ terminus_font ];
    keyMap = "colemak";
  };

  users.users.suhaylmv = {
    isNormalUser = true;
    description = "Suhayl";
    extraGroups = [ "wheel" "video" "storage" "input" "docker" ];
  };

  nixpkgs.config.allowUnfree = true;

  # Package fixes. An overlay swaps a package for a modified copy everywhere.
  nixpkgs.overlays = [
    (final: prev: {
      # nixpkgs (Dec 1) renames "Name=tana" in tana.desktop, but upstream's
      # file already says "Name=Tana Outliner", so the rename fails the build.
      # Drop this once nixpkgs fixes it (try removing it after a flake update).
      tana = prev.tana.overrideAttrs { postFixup = ""; };

      # File Roller tries its backends in a fixed order, and libarchive comes
      # first, so it handled zip/7z even with 7-Zip installed. Move libarchive
      # to the end: 7-Zip (_7zz) now gets every format it can read and write,
      # libarchive stays the fallback for the rest. (No setting for this exists.)
      file-roller = prev.file-roller.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/fr-init.c \
            --replace-fail 'register_archive (fr_archive_libarchive_get_type ());' "" \
            --replace-fail 'register_archive (fr_command_zoo_get_type ());' \
              'register_archive (fr_command_zoo_get_type ());
          #if ENABLE_LIBARCHIVE
          register_archive (fr_archive_libarchive_get_type ());
          #endif'
        '';
      });
    })
  ];
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.iosevka
    nerd-fonts.blex-mono
    nerd-fonts.geist-mono
    nerd-fonts.monaspace
    nerd-fonts.commit-mono
    jetbrains-mono
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = "catppuccin-mocha-dark-cursors";
    XCURSOR_SIZE  = "24";
    NIXOS_OZONE_WL = "1"; # Electron/Chromium apps use native Wayland
  };
  environment.localBinInPath = true;

  programs.dconf.enable = true;

  # also creates hyprlock's PAM service
  programs.hyprlock.enable = true;

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib   # libstdc++
    zlib
    openssl
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  environment.systemPackages = with pkgs; [
    # system utils
    vim
    wget
    killall
    zip
    unzip
    btop
    tree
    file
    atuin
    nitch
    fzf
    zoxide
    yazi
    ffmpeg-full
    file-roller
    unrar
    ncdu
    exfatprogs
    rclone                   # Google Drive uploads (config + token outside this repo)

    # daemons & dependencies
    wl-clipboard
    clipse                   # clipboard history
    impala                   # Wi-Fi TUI (iwd)
    wiremix                  # PipeWire audio mixer TUI
    bluetui                  # Bluetooth TUI
    brightnessctl
    playerctl
    quickshell
    hyprsunset               # night light (warm screen); schedule lives in quickshell/NightLight.qml
    libnotify                # notify-send, for testing notifications

    # hypr
    hypridle
    grimblast                # screenshots
    satty                    # screenshot annotation
    wl-screenrec             # screen recording (bin/record)
    slurp                    # area picker for bin/record
    hyprpicker
    hyprpolkitagent

    # basic apps
    libreoffice
    hunspell            # spell checking for LibreOffice
    hunspellDicts.en_US
    hunspellDicts.es_ES
    nautilus
    ghostty
    gnome-calculator
    mpv
    vlc
    xdg-utils
    papirus-icon-theme
    kdePackages.ocean-sound-theme   # Quickshell's sounds (Sounds.qml)
    zathura
    inlyne
    shotwell
    foliate
    gnome-disk-utility
    snapshot
    _7zz                     # also File Roller's backend (see the overlay above)
    peazip
    vesktop
    papers

    # theming
    catppuccin-cursors.mochaDark

    # apps
    gapless
    mailspring
    obsidian
    tana
    blanket
    zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
    yt-dlp
    qbittorrent
    anki
    telegram-desktop
    obs-studio
    # SCID is Tk, an X11 app: Hyprland gives X apps real pixels
    # (xwayland.force_zero_scaling, so they're sharp), and Tk then has to
    # scale itself. XWayland always reports 96 dpi (Tk scaling 1.333 px per
    # point); x1.33 for the monitor = 1.773. This replaces the stock `scid`
    # launcher, which runs SCID's start.tcl the same way, minus the scaling.
    (writeShellScriptBin "scid" ''
      export TCLLIBPATH="${tk}/lib/tk8.6''${TCLLIBPATH:+ $TCLLIBPATH}"
      exec ${scid}/bin/tkscid ${writeText "scid-scaled.tcl" ''
        package require Tk 8.6
        tk scaling 1.773
        source ${scid}/share/tcl/start.tcl
      ''} "$@"
    '')
    google-chrome

    # dev tools
    zed-editor
    postman
    insomnia
    httpie
    git
    stow
    gh
    lazygit
    lazydocker
    jq
    yq-go
    curl
    gnumake
    ripgrep
    fd
    tree-sitter
    shfmt
    claude-code
    llm-agents.packages."${pkgs.stdenv.hostPlatform.system}".codex
    antigravity-cli
    antigravity-acp
    opencode
    typst
    tinymist
    typstyle
    libxkbcommon
    devenv
    herdr
    herdr-app.packages."${pkgs.stdenv.hostPlatform.system}".herdr-app
    herdr-app.packages."${pkgs.stdenv.hostPlatform.system}".herdr-core
    just

    # go & backend
    go
    gopls
    golangci-lint
    protobuf
    protoc-gen-go
    protoc-gen-go-grpc
    buf
    grpcurl
    openapi-generator-cli
    postgresql
    redis

    # frontend & typescript
    nodejs
    typescript-language-server
    pnpm
    bun
    typescript
    tailwindcss_4

    # other languages
    python3
    gcc
    cargo
    lua-language-server
    stylua
    nixd
    nixfmt
  ];

  # ZSH
  programs.zsh.enable = true;
  users.users.suhaylmv.shell = pkgs.zsh;
  # .zshrc runs compinit itself; a second one rebuilds the cache every start
  programs.zsh.enableGlobalCompInit = false;
  programs.zsh.promptInit = "";

  virtualisation.docker.enable = true;

  # Flatpak
  services.flatpak.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.common.default = "*";
  };

  # Nautilus needs this for thumbnails and trash
  services.gvfs.enable = true;

  programs.hyprland.enable = true;
  systemd.user.targets.hyprland-session = {
    description = "Hyprland compositor session";
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "start-hyprland";
        user = "suhaylmv";
      };
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.power-profiles-daemon.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  # release of the first install, don't bump it
  system.stateVersion = "25.11";
}
