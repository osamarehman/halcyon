#!/usr/bin/env bash
# Per-user dev setup. Everything here installs into the home folder, because /usr is read-only
# on this OS and toolchains update faster than the image does. Safe to run again.
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
have() { command -v "$1" >/dev/null 2>&1; }
step() { printf '\n== %s ==\n' "$1"; }

step "Docker access"
# The docker group ships in /usr/lib/group, which usermod cannot edit; copy it to /etc/group first.
if ! id -nG "$USER" | grep -qw docker; then
    grep -q '^docker:' /etc/group || getent group docker | sudo tee -a /etc/group >/dev/null
    sudo usermod -aG docker "$USER"
    echo "Added $USER to the docker group. Log out and back in for it to apply."
fi

step "Rust"
have rustup || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path

step "mise: Node, Python, Bun, Go, Java, Bitwarden CLI"
have mise || curl -fsSL https://mise.run | sh
mise use --global node@lts python@3 bun@latest go@latest java@temurin-21 bitwarden@latest
grep -q 'mise activate' "$HOME/.bashrc" 2>/dev/null || echo 'eval "$(mise activate bash)"' >> "$HOME/.bashrc"

step "uv"
have uv || curl -LsSf https://astral.sh/uv/install.sh | sh

step "Claude Code"
have claude || curl -fsSL https://claude.ai/install.sh | bash

step "Zed"
have zed || curl -f https://zed.dev/install.sh | sh

step "Cap"
# Cap ships a .deb and an .rpm. Neither can be installed on a read-only /usr, so unpack the .rpm at home.
cap="$HOME/.local/opt/cap"
if ! have cap && [[ ! -x "$cap/usr/bin/Cap" ]]; then
    tmp="$(mktemp -d)"
    if curl -fL -o "$tmp/cap.rpm" "${CAP_RPM_URL:-https://cap.so/download/linux-rpm}" &&
        ( cd "$tmp" && rpm2cpio cap.rpm | cpio -idm --quiet ) && [[ -x "$tmp/usr/bin/Cap" ]]; then
        mkdir -p "$cap" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
        cp -r "$tmp/usr" "$cap/"
        for bin in Cap cap-cli cap-muxer; do ln -sfn "$cap/usr/bin/$bin" "$HOME/.local/bin/$bin"; done
        ln -sfn "$cap/usr/bin/cap-cli" "$HOME/.local/bin/cap"
        cp -r "$cap/usr/share/icons/." "$HOME/.local/share/icons/"
        sed "s|^Exec=[^ ]*|Exec=$cap/usr/bin/Cap|" "$cap/usr/share/applications/Cap.desktop" \
            > "$HOME/.local/share/applications/Cap.desktop"
    else
        echo "Skipped: could not download or unpack Cap. Run this again to retry."
    fi
    rm -rf "$tmp"
fi

step "AB Download Manager"
[[ -d "$HOME/.local/ABDownloadManager" ]] || have ABDownloadManager || \
    bash <(curl -fsSL https://raw.githubusercontent.com/amir1376/ab-download-manager/master/scripts/install.sh)

step "Claude Code: tell agents how this OS works"
mkdir -p "$HOME/.claude"
import_line='@/usr/share/halcyon/AGENTS.md'
touch "$HOME/.claude/CLAUDE.md"
grep -qxF "$import_line" "$HOME/.claude/CLAUDE.md" || printf '\n%s\n' "$import_line" >> "$HOME/.claude/CLAUDE.md"

printf '\nDone. Open a new terminal so the new tools are on your PATH.\n'
