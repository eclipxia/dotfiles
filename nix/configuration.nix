{ config, pkgs, pkgsUnstable, ... }:


{
  imports = [
    ./hardware-configuration.nix
  ];

  networking = {
    hostName = "<hostname>";
    networkmanager.enable = true;
  };

  users.users.<user> = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" ];
    # separate profile from systemPackages: proton-pass and protonmail-desktop collide on share/app.asar
    packages = [ pkgs.proton-pass ];
  };
  programs.zsh.enable = true;
  programs.git.enable = true;
  services.openssh.enable = true;

  # qemu-kvm, OVMF, virtiofsd and the dnsmasq NAT network come with libvirtd
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };
  programs.virt-manager.enable = true;

  programs.steam.enable = true;
  services.flatpak.enable = true;

  environment.shellAliases = {
    v = "nvim";
    c = "clear";
  };

  # Desktop: niri (default session) and sway
  services.displayManager = {
    ly.enable = true;
    defaultSession = "niri";
  };
  programs.niri.enable = true;
  programs.xwayland.enable = true;

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ]; # also used for Wayland
  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # RTX 20 series and newer; set false for GTX 10 series and older
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  services.libinput.enable = true;

  # Audio / bluetooth
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  services.printing.enable = true;
  security.polkit.enable = true;
  services.fprintd.enable = true;

  programs.firefox.enable = true;
  environment.sessionVariables = {
    BROWSER = "chromium";
    EDITOR = "nvim";
  };
  xdg.mime.defaultApplications = {
    "text/html" = "chromium-browser.desktop";
    "x-scheme-handler/http" = "chromium-browser.desktop";
    "x-scheme-handler/https" = "chromium-browser.desktop";
  };
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "America/New_York";

  environment.systemPackages = with pkgs; [
    # shell / dev
    git
    curl
    tmux
    zsh-autosuggestions
    zoxide
    ripgrep
    fzf
    eza
    bat
    starship
    btop
    shellcheck
    clang
    go
    luarocks
    python3
    nodejs
    zip
    unzip

    # terminals / browsers
    kitty
    brave
    chromium

    # desktop helpers (niri + sway)
    wl-clipboard
    cliphist
    fuzzel
    rofi
    dunst
    grimblast
    swww
    nwg-look
    showmethekey

    # apps
    gthumb
    zathura
    mpv
    libreoffice
    obs-studio
    thunderbird
    obsidian
    tribler
    cava
    element-desktop
    signal-desktop
    vesktop

    # proton: vpn, mail (+ calendar inside the app), bridge for IMAP clients, drive via rclone
    protonvpn-gui
    protonmail-desktop
    protonmail-bridge
    rclone

    # hardware / disks
    android-tools
    logiops
    ntfs3g
    simple-mtpfs
    parted

    # virtualization
    virt-viewer
    libguestfs
  ] ++ (with pkgsUnstable; [
    waybar
    neovim
    vim
    claude-code
    codex
  ]);

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bootloader.
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.registry = {
    nixpkgs.to = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-26.05";
    };

    nixpkgs-unstable.to = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-unstable";
    };
  };
  system.stateVersion = "26.05";
}
