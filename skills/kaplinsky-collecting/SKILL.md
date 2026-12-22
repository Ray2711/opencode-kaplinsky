---
name: kaplinsky-collecting
description: Collect semi-static machine facts into the dossier's system section using only shell tools.
---

# Collecting

Collect `system` on first meeting or refresh it when the machine noticeably
changed (OS, tools, disks). Use only shell tools that are always present:
`bash` + coreutils on Linux/macOS, PowerShell on Windows. Never assume
Python, Node or other software is installed.

## Rules

- Semi-static facts only: what changes rarely — OS, hardware, displays,
  disks and labels, default apps, session, tool versions, package managers,
  drivers, desktop stack.
- Not collected: free RAM/disk, uptime, load, battery, package lists, IPs,
  serial numbers, UUIDs, MAC addresses.
- Write only what is present: a missing tool, device or feature is omitted
  (no `null`, no `absent`, no empty lists).
- Save into `system` plus top-level `collected: {at: <ISO 8601>, by: <what
  collected it>}`, merging into `.kaplinsky.yaml` (project root, else
  `~/.kaplinsky.yaml`) without touching `briefing` or `mistakes`.

## Fields

Keys, types, allowed values and order come from the `system` section of
`dossier.schema.yaml` (installed next to `AGENT.md`). Write only keys from
it; omit what has no value.

Fixed lists to probe by `command -v` (missing ones are omitted). These
lists say what to look for, not what must be installed:

- tools: `python3 node bun deno go cargo java git gh curl wget jq yq rg fd
  ffmpeg sqlite3 make cmake clang xcode shellcheck mise pyenv asdf direnv`
- package managers: `brew uv uvx pip pipx npm pnpm yarn`; on Linux also
  `apt dnf pacman zypper apk xbps nix rpm-ostree flatpak snap`
- container: `docker podman`

## macOS (bash)

- os: `sw_vers` (`ProductVersion`, `BuildVersion`), `uname -r`, `uname -m`.
- hardware: `sysctl -n hw.model hw.memsize hw.ncpu machdep.cpu.brand_string`.
- displays: `system_profiler SPDisplaysDataType` (resolution, Retina,
  Main Display, Connection Type).
- session: `launchctl managername` (`Aqua` = gui), `$SSH_CONNECTION`.
- user: `id -un`, `$HOME`, `$SHELL`, `$SHELL --version`, `defaults read -g
  AppleLocale`, timezone from `readlink /etc/localtime`; admin via
  `id -Gn`; sudo via `sudo -n true` (no prompt).
- default_apps: `defaults read com.apple.LaunchServices/com.apple.launchservices.secure`
  — LSHandlers for `http`, `mailto`, `public.html`, `.txt`, `public.folder`,
  `com.adobe.pdf`; terminal from `$TERM_PROGRAM`.
- storage: `diskutil info` per volume (`Volume Name`, `File System
  Personality`, `Mount Point`, `Device Location`, `Disk Size`, `Encrypted`).
- macos: Rosetta by `/Library/Apple/usr/libexec/oah` or
  `pkgutil --pkg-info=com.apple.pkg.RosettaUpdateAuto`.

## Linux (bash)

- linux: `/etc/os-release` (`ID`, `VERSION_ID`, `ID_LIKE` → derived
  `family`); init from `/proc/1/comm`; `$XDG_CURRENT_DESKTOP`,
  `$XDG_SESSION_TYPE`, `$DESKTOP_SESSION`; window_manager/compositor from
  session env and running processes; gui_shell from known shells (Noctalia,
  Quickshell, Waybar, Eww, AGS); theme/icon_theme via `gsettings` or
  `$GTK_THEME`; boot_mode via `[ -d /sys/firmware/efi ]`; immutable via
  `/run/ostree-booted`.
- gpu_drivers: `lspci -k` (`Kernel driver in use`), NVIDIA proprietary vs
  open via `/proc/driver/nvidia/version`; dkms via `dkms status`.
- graphics: `vulkaninfo --summary`, `glxinfo -B` (when present).
- gaming: steam via `steam --version` or `flatpak list`; proton from
  `~/.steam/steam/steamapps/common/Proton*`,
  `~/.steam/root/compatibilitytools.d`, `~/.local/share/Steam/compatibilitytools.d`;
  wine, lutris, heroic, bottles, mangohud, gamemode, gamescope, egs by
  `command -v` + version.
- displays: `xrandr --query` (X11), `wlr-randr`/`swaymsg -t get_outputs`
  (wlroots); omit when unavailable.
- default_apps: `xdg-settings get default-web-browser`, `xdg-mime query
  default` for `x-scheme-handler/mailto`, `text/plain`, `inode/directory`,
  `application/pdf`; terminal from the process tree.
- storage: `lsblk -o LABEL,MOUNTPOINT,FSTYPE,SIZE,HOTPLUG`.
- hardware: `/sys/class/dmi/id/product_name`, `/proc/cpuinfo` model name,
  RAM from `/proc/meminfo` `MemTotal`, disk from `lsblk`.

## Windows (PowerShell)

- os/windows: `HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion`
  (`ProductName`, `DisplayVersion`, `CurrentBuild`, `UBR`, `EditionID`),
  `$PSVersionTable.PSVersion`, firmware via `Get-ComputerInfo` or
  `bcdedit`, `wsl --status` / `wsl -l -q`.
- hardware: `Get-CimInstance Win32_ComputerSystem` (Model, RAM),
  `Win32_Processor`, `Win32_VideoController`, `Win32_LogicalDisk`.
- storage: `Get-Volume`; user: `$env:USERNAME`, admin via `whoami /groups`.
- default_apps: `UserChoice` ProgId under `HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts` and `UrlAssociations`.
- tools/package_managers/container: `Get-Command` + `--version`.
