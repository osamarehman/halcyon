# Finish the theme for your user: libadwaita apps and Flatpaks
apply-theme:
    /usr/libexec/halcyon/apply-theme.sh

# Install the per-user dev toolchain: Rust, Node, Python, Zed, Claude Code, Bitwarden CLI, Cap, AB Download Manager
setup-dev:
    /usr/libexec/halcyon/setup-dev.sh

# Set up Mission Center: network per app, temperature charts, open at login
setup-monitor:
    /usr/libexec/halcyon/setup-monitor.sh

# Restore a Zen profile copied from Windows. Example: ujust import-zen /run/media/$USER/SHARED/linux-migration/zen
import-zen path:
    /usr/libexec/halcyon/import-zen.sh "{{ path }}"

# Copy CS2 from a Windows Steam library. Example: ujust import-cs2 /run/media/$USER/Data/SteamLibrary
import-cs2 path:
    /usr/libexec/halcyon/import-cs2.sh "{{ path }}"
