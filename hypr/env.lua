-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Opt out of telemetry (true also exports to systemd --user and D-Bus for GUI apps)
hl.env("DO_NOT_TRACK", "1", true)
hl.env("T3CODE_OTEL_SDK_DISABLED", "true", true)
