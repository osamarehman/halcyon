#!/usr/bin/env bash
# Installs the WhiteSur GTK theme, icons and cursors system-wide at image build time.
set -euo pipefail

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
# The installers write caches under $HOME; keep that out of the image.
export HOME="$work/home"
mkdir -p "$HOME"
# The GTK theme installer looks up the calling user and exits silently when USER is unset,
# which it is in an image build.
export USER=root LOGNAME=root
# There is no terminal in a build; the installer's progress animation needs one unless silenced.
export TERM=xterm

clone() {
    git clone --depth 1 "https://github.com/vinceliuice/$1.git" "$work/$1"
}

clone WhiteSur-gtk-theme
clone WhiteSur-icon-theme
clone WhiteSur-cursors

# With no colour flag the installer writes both WhiteSur-Light and WhiteSur-Dark.
( cd "$work/WhiteSur-gtk-theme" && ./install.sh --silent-mode -d /usr/share/themes )
( cd "$work/WhiteSur-icon-theme" && ./install.sh -d /usr/share/icons )
# As root the cursor installer targets /usr/share/icons/WhiteSur-cursors.
( cd "$work/WhiteSur-cursors" && ./install.sh )

# Fail the build here, not at first login, if a name the desktop defaults rely on is missing.
for path in \
    /usr/share/themes/WhiteSur-Dark/gtk-4.0/gtk.css \
    /usr/share/themes/WhiteSur-Dark/gnome-shell \
    /usr/share/icons/WhiteSur-dark/index.theme \
    /usr/share/icons/WhiteSur-cursors/index.theme; do
    [[ -e "$path" ]] || { echo "WhiteSur install is missing $path" >&2; exit 1; }
done
