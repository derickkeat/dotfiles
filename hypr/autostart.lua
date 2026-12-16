-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function () 
	hl.exec_cmd("systemctl --user start hyprpolkitagent") 
	hl.exec_cmd("mako")
	hl.exec_cmd("qs")
	hl.exec_cmd("wl-clip-persist --clipboard regular")
	hl.exec_cmd("hypridle")
end)
