#!/usr/bin/env bash
# Per-user half of the WhiteSur theme. The image sets the system defaults; this covers the two
# places a system default cannot reach: libadwaita apps and sandboxed Flatpaks.
set -euo pipefail

theme=WhiteSur-Dark
src="/usr/share/themes/$theme"
[[ -d "$src" ]] || { echo "$src is missing" >&2; exit 1; }

# libadwaita apps ignore the GTK theme setting and only read ~/.config/gtk-4.0.
mkdir -p "$HOME/.config/gtk-4.0"
for item in gtk.css gtk-dark.css assets; do
    ln -sfn "$src/gtk-4.0/$item" "$HOME/.config/gtk-4.0/$item"
done

# Flatpaks cannot see /usr/share/themes, so give them a copy in the home folder.
mkdir -p "$HOME/.themes"
rsync -a --delete "$src/" "$HOME/.themes/$theme/"
flatpak override --user \
    --filesystem=xdg-config/gtk-4.0:ro \
    --filesystem=xdg-config/gtk-3.0:ro \
    --filesystem="$HOME/.themes:ro" \
    --env=GTK_THEME="$theme"

echo "Theme applied. Log out and back in to see it everywhere."
