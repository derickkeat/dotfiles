hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

       sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
       accel_profile = "flat", -- Disable pointer acceleration

        touchpad = {
            natural_scroll = false,
        },
    },
    cursor = {
        hide_on_key_press = true,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Keep the cursor visible on keypress in games or fullscreen windows
local hide_cursor = true

local function update_cursor_hide(w)
    local is_game = w ~= nil and (w.content_type == "game" or (w.fullscreen or 0) >= 2)
    local should_hide = not is_game
    if should_hide ~= hide_cursor then
        hide_cursor = should_hide
        hl.config({ ["cursor.hide_on_key_press"] = should_hide })
    end
end

hl.on("window.active", function(w)
    update_cursor_hide(w)
end)

hl.on("window.fullscreen", function(w)
    if w and w.active then
        update_cursor_hide(w)
    end
end)

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
-- hl.device({
--     name        = "epic-mouse-v1",
--     sensitivity = -0.5,
-- })
