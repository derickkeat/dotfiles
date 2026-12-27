#!/usr/bin/env bash
# Install dependencies, then symlink the configs in this repo into place.
set -euo pipefail

pkgs=(
	# Hyprland and the must-haves from https://wiki.hypr.land/useful-utilities/must-have/
	hyprland
	mako                        # notifications; started in hypr/autostart.lua
	quickshell                  # bar; started in hypr/autostart.lua
	pipewire wireplumber        # screen sharing; wpctl for the volume keys
	pipewire-audio              # sound card support, which pipewire lacks on its own
	pipewire-pulse pipewire-alsa
	pipewire-jack               # ffmpeg needs a JACK provider; pacman would otherwise offer jack2
	xdg-desktop-portal-hyprland
	xdg-desktop-portal-gtk      # file picker, which XDPH doesn't implement
	hyprpolkitagent
	qt5-wayland qt6-wayland
	noto-fonts                  # without a font, text renders as squares

	# Programs hypr/ launches
	ghostty nautilus hyprlauncher   # programs.lua
	hyprshutdown                    # SUPER + M
	hyprshot                        # SUPER + S and SUPER + SHIFT + S
	hypridle                        # idle daemon; started in hypr/autostart.lua
	hyprlock                        # lock screen; SUPER + L and hypr/hypridle.conf
	brightnessctl playerctl         # media keys in keybinds.lua (wpctl comes with wireplumber)
	wl-clip-persist                 # persistent clipboard; started in hypr/autostart.lua

	firefox
	git less
	neovim ripgrep
	tmux
	ufw                         # firewall; configured below

	# nvim-treesitter compiles parsers with the tree-sitter CLI, using base-devel's C compiler
	tree-sitter-cli base-devel
)
sudo pacman -Syu --needed "${pkgs[@]}"

# Bare-minimum desktop firewall: block unsolicited inbound traffic, allow all outbound
# https://wiki.archlinux.org/title/Uncomplicated_Firewall
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw --force enable
sudo systemctl enable --now ufw.service

# Bootstrap yay using git and base-devel above: https://github.com/Jguer/yay#installation
if ! command -v yay >/dev/null; then
	yay_dir=$(mktemp -d)
	# Go downloads read-only module directories into the build tree.
	trap 'chmod -R u+w "$yay_dir" && rm -rf -- "$yay_dir"' EXIT
	git clone https://aur.archlinux.org/yay.git "$yay_dir"
	makepkg --dir "$yay_dir" -sri
fi

aur_pkgs=(
	ttf-apple-emoji
)
yay -S --needed "${aur_pkgs[@]}"

DOTFILES="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# link <source> <target>: point <target> at <source>, backing up whatever is already there
link() {
	local src="$1" dest="$2"

	if [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
		echo "linked  $dest -> $src"
		return
	fi

	if [ -e "$dest" ] || [ -L "$dest" ]; then
		local backup
		backup="$dest.bak-$(date +%Y%m%d%H%M%S)"
		mv "$dest" "$backup"
		echo "backup  $dest -> $backup"
	fi

	mkdir -p "$(dirname "$dest")"
	ln -s "$src" "$dest"
	echo "linked  $dest -> $src"
}

# Prefer dark mode via the desktop portal. GTK 3 also needs its own setting.
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
link "$DOTFILES/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"

link "$DOTFILES/hypr" "$HOME/.config/hypr"
link "$DOTFILES/nvim" "$HOME/.config/nvim"
link "$DOTFILES/quickshell" "$HOME/.config/quickshell"

# Private overrides from the dotfiles-personal submodule; a non-recursive clone leaves it empty
if [ -f "$DOTFILES/dotfiles-personal/install.sh" ]; then
	source "$DOTFILES/dotfiles-personal/install.sh"
fi
