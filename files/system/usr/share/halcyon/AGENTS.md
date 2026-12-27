# This machine runs an image-based OS

The OS is a custom Bazzite (Fedora Atomic) image called halcyon. `/usr` is read-only and is replaced
whole on every update. Work with that instead of around it.

## Installing software

- Do not run `dnf install` or `rpm-ostree install` to add tools. `dnf` fails on a read-only `/usr`,
  and layering with `rpm-ostree` slows every update.
- Language toolchains and versions: `mise use` (Node, Python, Bun, Go, Java), `rustup` for Rust, `uv` for Python projects.
- Command-line tools: `brew install <name>` if `brew` is present, otherwise `mise use -g <name>` or `cargo install`.
- Desktop apps: `flatpak install flathub <id>`.
- Anything that needs a normal mutable distro or system packages: `distrobox create` then `distrobox enter`.
- A package every boot needs (a driver, a system service): add it to `recipes/recipe.yml` in the image repo. Ask the user first.

## What is already here

- Containers: `docker` and `docker compose` (Docker Engine, no Docker Desktop), `podman`, `distrobox`.
- Build tools: `gcc`, `g++`, `clang`, `make`, `cmake`, `pkg-config`, OpenSSL headers.
- CLI: `git`, `gh`, `rg`, `fd`, `jq`, `adb`, `fastboot`.
- Monitoring: Mission Center (Flatpak) and Vitals in the top bar. `nethogs` works without root for the `wheel` group.
- GPU: NVIDIA with the open kernel modules. Containers get the GPU through the NVIDIA container toolkit.

## Paths and writes

- The home folder is `/var/home/<user>`; `/home` is a symlink to it.
- Writable: the home folder, `/etc`, `/var`, `/tmp`. Read-only: `/usr`, `/opt` contents shipped by the image.
- Per-user binaries go in `~/.local/bin`.

## System tasks

- `ujust` lists maintenance recipes. This image adds `ujust setup-dev`, `ujust setup-monitor`, `ujust apply-theme`,
  `ujust import-zen` and `ujust import-cs2`.
- Update: `ujust update`. Roll back a bad update: `rpm-ostree rollback`, then reboot.
- System changes that need a reboot are normal here. Say so instead of looking for a live workaround.
