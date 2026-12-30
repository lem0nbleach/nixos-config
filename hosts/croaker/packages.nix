{
  config,
  pkgs,
  inputs,
  ...
}:

let
  librepodsPKG = inputs.librepods.packages.x86_64-linux.default;
  # 26.05's vesktop 1.6.5 is incompatible with the current Vencord bundle and
  # breaks Wayland screen sharing; 1.6.9 has the fixed screenshare picker.
  vesktopPKG = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.vesktop;

in
{
  # Allowing unfree software
  nixpkgs.config.allowUnfree = true;


  environment.systemPackages = with pkgs; [
    ripgrep
    gcc
    vscode
    zed-editor
    wget
    kitty
    foot
    bash
    pipewire
    wireplumber
    ffmpeg-full
    yt-dlp
    vesktopPKG
    xdg-desktop-portal-gtk
    xdg-utils
    hyprutils
    home-manager
    mangohud
    goverlay
    lm_sensors
    swaynotificationcenter
    fastfetch
    waybar
    pavucontrol
    htop
    yazi
    fzf
    zsh-autocomplete
    unzip
    zip
    prismlauncher
    jdk
    lemurs
    hyprpicker
    sbctl
    freecad
    blender
    chromium
    libreoffice-qt6-fresh
    egl-wayland
    appimage-run
    xdotool
    xprop
    xxd
    xwininfo
    xrandr
    yad
    orca-slicer
    mumble
    brave
    tor-browser
    vlc
    v4l-utils
    screen
    element-desktop
    wine-wayland
    winbox4
    obsidian
    krita
    yadm
    rofi
    sqlitebrowser
    lutris
    nwg-look
    candy-icons
    bibata-cursors
    fluent-gtk-theme
    activitywatch
    rojo
    osu-lazer-bin
    bat
    mpv
    gale
    typst
    openscad-unstable
    ansible
    atlauncher
    talosctl
    kubectl
    onlyoffice-desktopeditors
    librepodsPKG
    todoist-electron
    slack
    presenterm
    jellyfin-desktop
    easyeffects
    openconnect
    networkmanager-openconnect
    sshpass
  ];

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [

  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    nerd-fonts._0xproto
    nerd-fonts.droid-sans-mono
    font-awesome
    jetbrains-mono
    texlivePackages.alfaslabone
  ];
}
