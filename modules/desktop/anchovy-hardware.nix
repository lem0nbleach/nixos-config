{ config, lib, pkgs, ... }:

let
  # pam_exec reports success when this script exits 0, which lets the PAM
  # rule below jump over pam_fprintd while docked. "Docked" here means an
  # external DRM connector is connected.
  isDocked = pkgs.writeShellScriptBin "is-docked" ''
    for status in /sys/class/drm/card*-*/status; do
      [ -e "$status" ] || continue
      case "$status" in
        *-eDP-*|*-Writeback-*) continue ;;
      esac
      read -r state < "$status" || true
      if [ "$state" = "connected" ]; then
        exit 0
      fi
    done

    exit 1
  '';

  fprintServices = [
    "ly"
    "swaylock"
    "sudo"
    "login"
    "su"
    "polkit-1"
    "vlock"
    "passwd"
    "chfn"
    "chsh"
    "sshd"
  ];
in
lib.mkIf config.anchovy {
  services.fprintd.enable = true;

  # Skip pam_fprintd while docked: pam_exec returning success jumps over the
  # immediately following fprintd rule, otherwise execution falls through to
  # the normal password stack.
  security.pam.services = lib.genAttrs fprintServices (name: {
    fprintAuth = true;
    rules.auth.skip-fprint-when-docked = {
      enable = true;
      order = config.security.pam.services.${name}.rules.auth.fprintd.order - 1;
      control = "[success=1 default=ignore]";
      modulePath = "${pkgs.pam}/lib/security/pam_exec.so";
      args = [
        "quiet"
        "quiet_log"
        "${isDocked}/bin/is-docked"
      ];
    };
  });

  # Closing the lid must actually suspend. It used to be "lock", which logind
  # only turns into a lock-session request; with no locker installed that was a
  # no-op, so the laptop stayed awake with the session open.
  # HandleLidSwitchDocked also covers the "more than one display connected"
  # case, so closing the lid while the external monitor is attached leaves the
  # session running (Hyprland then disables eDP-1 via the lid-switch binding).
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandleSuspendKey = "suspend";
    KillUserProcesses = false;
  };

  systemd.services.kill-fprintd = {
    description = "Kill fprintd before sleep";
    before = [ "sleep.target" ];
    wantedBy = [ "sleep.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe pkgs.killall} fprintd";
    };
  };

  # Let Hyprland's XF86PowerOff binding run hyprshutdown instead of logind
  # powering off immediately. The inhibitor only exists while the graphical
  # session is active, so the power key keeps logind's default poweroff
  # behavior at the login screen and outside Hyprland.
  systemd.user.services.hyprland-power-key-inhibitor = {
    description = "Let Hyprland handle the power key";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = ''${pkgs.systemd}/bin/systemd-inhibit --what=handle-power-key --mode=block --who=Hyprland --why="Hyprland handles the power key" ${pkgs.coreutils}/bin/sleep infinity'';
    };
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/%k/brightness"
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
    ACTION=="add", SUBSYSTEM=="leds", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/leds/%k/brightness"
    ACTION=="add", SUBSYSTEM=="leds", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
  '';
}
