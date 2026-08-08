{ lib, ... }:
let
  port = 28321;
in
{
  services.stirling-pdf = {
    enable = true;
    environment = {
      # Loopback only; Tailscale Serve fronts it with TLS.
      SERVER_HOST = "127.0.0.1";
      SERVER_ADDRESS = "127.0.0.1";
      SERVER_PORT = port;
      SYSTEM_ENABLEANALYTICS = false;
      # Seeds admin/stirling on first start only, then forces a password
      # change at first login. Users live in /var/lib/stirling-pdf.
      SECURITY_ENABLELOGIN = true;
    };
  };

  # The unit's DynamicUser/RuntimeDirectory sandboxing leaves /run private
  # and read-only. nixpkgs' libreoffice-wrapped `soffice` script hardcodes a
  # D-Bus session-bus tmp dir at /run/user/$(id -u)/libreoffice-dbus (not
  # XDG_RUNTIME_DIR) whenever DBUS_SESSION_BUS_ADDRESS is unset, and since
  # the wrapper runs under `bash -e`, that mkdir failure aborts the script
  # before it reaches its own /tmp fallback. Headless conversion doesn't
  # need a session bus, so pre-set the address to skip the block entirely.
  systemd.services.stirling-pdf.environment = {
    XDG_RUNTIME_DIR = "%t/stirling-pdf";
    DBUS_SESSION_BUS_ADDRESS = "disabled:";
  };

  # ProcSubset=pid (upstream module hardening) mounts /proc with
  # subset=pid, hiding non-PID files like /proc/version. LibreOffice's
  # oosplash reads /proc/version at startup and aborts the office->PDF
  # conversion with "/proc not mounted" when it's missing, so restore
  # full /proc visibility for this unit. ProtectProc=invisible (hiding
  # other processes' /proc/<pid> entries) stays in effect.
  systemd.services.stirling-pdf.serviceConfig.ProcSubset = lib.mkForce "all";

  # The unit's SystemCallFilter denies @privileged, which transitively
  # includes @chown. LibreOffice's configmgrWriter calls chown()/fchown()
  # while writing its config registry during office->PDF conversion and
  # gets killed with SIGSYS as a result. Keep @privileged blocked (it
  # covers far more than chown) and instead add an explicit allow rule for
  # just chown/fchown, which systemd applies with precedence over the
  # broader deny group. CapabilityBoundingSet="" already strips CAP_CHOWN,
  # so the syscall can't actually change ownership to another user anyway.
  systemd.services.stirling-pdf.serviceConfig.SystemCallFilter = lib.mkForce [
    "~@cpu-emulation @debug @keyring @mount @obsolete @privileged @clock @setuid"
    "chown fchown"
  ];

  blair.tailscaleServe.backends.stirling = port;
}
