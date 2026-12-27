#!/usr/bin/env bash
# Per-user half of the monitoring setup: Mission Center's charts, opening it at login, and top bar
# temperatures for sensors this machine has. The image provides the apps, nethogs and the defaults.
set -euo pipefail

app=io.missioncenter.MissionCenter

flatpak info "$app" >/dev/null 2>&1 || flatpak install -y flathub "$app"

# Mission Center writes its settings when it closes, so close it before changing them.
flatpak kill "$app" 2>/dev/null || true
# The graph numbers are positions in its right-click menus: CPU temperature, GPU memory, GPU temperature.
while read -r key value; do
    flatpak run --command=gsettings "$app" set "$app" "$key" "$value" </dev/null
done <<'SETTINGS'
performance-page-cpu-graph-bottom 3
performance-page-gpu-graph-middle 2
performance-page-gpu-graph-bottom 5
performance-page-network-use-bytes true
performance-smooth-graphs true
apps-page-remember-sorting true
window-width 1250
window-height 850
SETTINGS

mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/$app.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Mission Center
Icon=$app
Exec=flatpak run $app
DESKTOP

names="$(cat /sys/class/hwmon/hwmon*/name 2>/dev/null || true)"
sensors="'_processor_usage_'"
if grep -qx k10temp <<<"$names"; then sensors+=", '_temperature_k10temp_tctl_'"
elif grep -qx coretemp <<<"$names"; then sensors+=", '_temperature_coretemp_cpu_0_'"; fi
sensors+=", '_memory_usage_'"
if grep -qx spd5118 <<<"$names"; then sensors+=", '_temperature_spd5118_temp1_'"; fi
sensors+=", '_gpu#1_utilization_', '_temperature_gpu_', '__network-rx_max__', '__network-tx_max__'"
dconf write /org/gnome/shell/extensions/vitals/hot-sensors "[$sensors]"

# Vitals only reads the sensor list when it starts.
vitals=Vitals@CoreCoding.com
if gnome-extensions info "$vitals" >/dev/null 2>&1; then
    gnome-extensions disable "$vitals"
    sleep 1
    gnome-extensions enable "$vitals"
fi

echo "Done. Mission Center opens at login. Right-click a chart to change what it shows."
