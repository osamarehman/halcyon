# Halcyon: a custom Bazzite image for gaming and development

A Linux desktop image built with [BlueBuild](https://blue-build.org) on top of
[Bazzite](https://bazzite.gg) (`bazzite-gnome-nvidia-open`, Fedora Atomic): GNOME with a dark macOS-style
WhiteSur theme, NVIDIA drivers, Steam, Docker and a dev toolchain.

**Website:** https://osamarehman.github.io/halcyon/

![Halcyon desktop: Bazzite GNOME with a dark macOS-style WhiteSur theme and dock](docs/screenshots/halcyon-bazzite-gnome-macos-theme-desktop.webp)

This is one person's setup. You can use it as it is, or fork it to build your own Bazzite image.

## What is in the image

| Area | Contents |
|---|---|
| Base | Bazzite GNOME, NVIDIA open kernel modules, Steam |
| Theme | WhiteSur Dark (GTK, shell, icons, cursors), Dash to Dock, Blur my Shell, Multi Monitor Bar, window buttons on the left |
| Browsers | Brave (rpm), Zen and Chrome (Flatpak) |
| Apps | LibreOffice, qBittorrent, mpv, Flatseal, Bitwarden (Flatpak) |
| Monitoring | Mission Center with network speed per app (`nethogs`), Vitals in the top bar |
| Containers | Docker Engine with compose and buildx, plus Bazzite's podman and distrobox |
| Dev | gcc, clang, make, cmake, OpenSSL headers, gh, ripgrep, fd, jq, adb, fastboot |

Per-user tools are not baked in, because they update faster than the image. `ujust setup-dev` installs
Rust, Node, Python, Bun, Go, Java, uv, Zed, Claude Code, Bitwarden CLI, Cap and AB Download Manager into the home folder.

## Install

1. Install stock Bazzite (GNOME, NVIDIA open) from its ISO onto the target disk.
2. Switch to this image, then reboot:

   ```bash
   sudo bootc switch ghcr.io/osamarehman/halcyon:latest
   systemctl reboot
   ```

3. Switch again with signature checking on, then reboot:

   ```bash
   sudo bootc switch --enforce-container-sigpolicy ghcr.io/osamarehman/halcyon:latest
   systemctl reboot
   ```

## First login

```bash
ujust apply-theme   # theme for libadwaita apps and Flatpaks
ujust setup-dev     # toolchains, Zed, Claude Code, Bitwarden CLI, Cap, AB Download Manager
ujust setup-monitor # Mission Center charts, open at login, top bar temperatures
```

`nethogs` can read network traffic without a password for anyone in the `wheel` group, so any program
running as an administrator account can too. To turn that off, remove the `setcap` line from the recipe.
The Mission Center setup is also available [on its own](https://github.com/osamarehman/mission-center-setup)
for other distributions.

## Moving from Windows

On Windows, with every browser closed:

```powershell
pwsh -File migrate\backup-windows.ps1 -Dest E:\linux-migration
```

On Linux:

```bash
ujust import-zen /run/media/$USER/SHARED/linux-migration/zen
ujust import-cs2 /path/to/SteamLibrary
```

Zen moves completely. Chrome and Brave only bring bookmarks: their cookies and saved passwords are
encrypted with a Windows key, so turn on Sync before leaving Windows.

## Changing the image

Edit `recipes/recipe.yml` and push. GitHub Actions rebuilds the image on every push and once a day;
the machine picks it up with `ujust update`.

- Desktop defaults: `files/system/etc/dconf/db/distro.d/50-halcyon`
- Theme install: `files/scripts/install-whitesur.sh`
- `ujust` recipes: `files/justfiles/halcyon.just`

## Who built this

I'm Usama Rehman, an independent systems and AI engineer. I build custom CRMs, AI phone agents and coded automations, deploy each one on its own server and stay on to run it. If you need a system built for your business, [start a project](https://www.usamarehman.dev/#contact).

## License

[MIT](LICENSE). This covers the recipe, scripts and documentation here. Bazzite, WhiteSur and the other
software in the image have their own licenses.
