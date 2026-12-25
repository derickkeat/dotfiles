-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Let Qt 6 read the system color scheme from the desktop portal.
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal", true)

-- Opt out of telemetry (true also exports to systemd --user and D-Bus for GUI apps)
hl.env("DO_NOT_TRACK", "1", true)
hl.env("T3CODE_OTEL_SDK_DISABLED", "true", true)
