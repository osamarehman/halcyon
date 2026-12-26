#!/usr/bin/env bash
# Copies Counter-Strike 2 from a Windows Steam library so Steam does not download all of it again.
# CS2 runs natively on Linux; after the copy Steam only fetches the Linux binaries.
# Usage: import-cs2.sh /path/to/SteamLibrary
set -euo pipefail

src="${1:?Usage: import-cs2.sh /path/to/SteamLibrary}"
game="Counter-Strike Global Offensive"
manifest="appmanifest_730.acf"
dest="$HOME/.local/share/Steam/steamapps"

[[ -d "$src/steamapps/common/$game" ]] || { echo "CS2 not found under $src/steamapps/common" >&2; exit 1; }
[[ -d "$dest" ]] || { echo "Start Steam once and sign in, then run this again." >&2; exit 1; }

if pgrep -x steam >/dev/null; then
    echo "Steam is running. Quit it fully (Steam > Exit) and run this again." >&2
    exit 1
fi

need_kb="$(du -sk "$src/steamapps/common/$game" | cut -f1)"
free_kb="$(df -Pk "$dest" | awk 'NR==2 {print $4}')"
if (( need_kb > free_kb )); then
    echo "Not enough space: need $((need_kb / 1048576)) GB, have $((free_kb / 1048576)) GB." >&2
    exit 1
fi

mkdir -p "$dest/common"
rsync -a --info=progress2 "$src/steamapps/common/$game/" "$dest/common/$game/"
cp "$src/steamapps/$manifest" "$dest/$manifest"

echo "Copied. Start Steam: it will verify CS2 and download only the Linux files."
