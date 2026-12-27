#!/usr/bin/env bash
# Restores a Zen profile copied from Windows by migrate/backup-windows.ps1.
# Usage: import-zen.sh /path/to/linux-migration/zen
set -euo pipefail

src="${1:?Usage: import-zen.sh /path/to/linux-migration/zen}"
[[ -d "$src/Profiles" ]] || { echo "No Profiles folder in $src" >&2; exit 1; }

# Match the process name, not the full command line: this script, ujust and a running
# "flatpak install app.zen_browser.zen" all have "zen" in their arguments.
if pgrep -x 'zen|zen-bin' >/dev/null || \
   flatpak ps --columns=application 2>/dev/null | grep -xF app.zen_browser.zen >/dev/null; then
    echo "Zen is running. Close it and run this again." >&2
    exit 1
fi

# Flatpak Zen keeps its data under ~/.var; a native install uses ~/.zen.
install_id=""
if flatpak info app.zen_browser.zen >/dev/null 2>&1; then
    dest="$HOME/.var/app/app.zen_browser.zen/.zen"
    # Zen derives this from its install path, /app/zen. Without an entry for it, Zen can start a new empty profile.
    install_id="2953CB39A2589173"
else
    dest="$HOME/.zen"
fi

# The real profile is the biggest one; Windows leaves empty placeholder profiles beside it.
profile="$(du -s "$src"/Profiles/*/ | sort -rn | head -1 | cut -f2-)"
profile="$(basename "$profile")"
echo "Importing profile: $profile"
echo "Into:              $dest"

if [[ -d "$dest" ]]; then
    backup="$dest.before-import.$(date +%Y%m%d-%H%M%S)"
    mv "$dest" "$backup"
    echo "Existing Zen data moved to $backup"
fi
mkdir -p "$dest/Profiles"
rsync -a --info=progress2 "$src/Profiles/$profile/" "$dest/Profiles/$profile/"

# These hold Windows paths. Zen rebuilds them on first start.
rm -f "$dest/Profiles/$profile/compatibility.ini" \
      "$dest/Profiles/$profile/addonStartup.json.lz4" \
      "$dest/Profiles/$profile/parent.lock" \
      "$dest/Profiles/$profile/.parentlock"

cat > "$dest/profiles.ini" <<EOF
[Profile0]
Name=Default
IsRelative=1
Path=Profiles/$profile
Default=1

[General]
StartWithLastProfile=1
Version=2
EOF

if [[ -n "$install_id" ]]; then
    printf '\n[Install%s]\nDefault=Profiles/%s\nLocked=1\n' "$install_id" "$profile" >> "$dest/profiles.ini"
    printf '[%s]\nDefault=Profiles/%s\nLocked=1\n' "$install_id" "$profile" > "$dest/installs.ini"
fi

echo "Done. Start Zen: cookies, logins, bookmarks and extensions should all be there."
