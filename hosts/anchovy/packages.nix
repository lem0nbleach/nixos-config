{ pkgs, inputs, ... }:
let
  stashPKG = inputs.stash.packages.x86_64-linux.default;
  librepodsPKG = inputs.librepods.packages.x86_64-linux.default;
  # 26.05's vesktop 1.6.5 is incompatible with the current Vencord bundle and
  # breaks Wayland screen sharing; 1.6.9 has the fixed screenshare picker.
  vesktopPKG = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.vesktop;

in
{
  environment.systemPackages = with pkgs; [
    # CLI Tools
    dig
    ripgrep
    fd
    zsh
    unzip
    zip
    gzip
    foot
    yazi
    dust
    lm_sensors
    microfetch
    bat
    zellij
    ansible
    stashPKG
    typst
    nix-tree
    openscad-lsp
    marksman
    bitwarden-cli
    talosctl
    kubectl

    # GUI Apps
    presenterm
    thunderbird
    obsidian
    vesktopPKG
    libreoffice
    networkmanagerapplet
    prismlauncher
    qalculate-qt
    kicad
    openscad-unstable
    todoist-electron
    todoist
    librepodsPKG
    slack
    jellyfin-desktop
    zed-editor

    # Games
    prismlauncher
    opentrack

    # Rice
    nwg-look
    bibata-cursors
    candy-icons

    # Media/Audio
    pavucontrol
    easyeffects
    pamixer

    # System Management
    libnotify

    # Programming
    gcc
    lua
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts._0xproto
    nerd-fonts.droid-sans-mono
    font-awesome
    jetbrains-mono
    texlivePackages.alfaslabone
    dejavu_fonts
    liberation_ttf
  ];

  nixpkgs.config.permittedInsecurePackages = [
    "electron-27.3.11"
    "openclaw-2026.6.33"
  ];
}
