# LibrePods for Linux (Rust)

This is the Rust rewrite of LibrePods for Linux (upstream branch `linux/rust`), with these additions from this fork:

- Redesigned one-page interface: AirPods pictures matched to your model, battery cards, listening mode tiles, grouped settings (the sidebar only appears when you manage several devices)
- Apple-like light/dark theme following the desktop setting (*LibrePods (follow system)* in Settings → Theme)
- French translation, picked automatically from the system language (force it with `LIBREPODS_LANG=fr` or `LIBREPODS_LANG=en`)
- New toggles: **Volume Swipe** and **Noise Control with One AirPod**
- Battery levels at the top of the tray menu
- **Low battery notifications** (20% then 10%), can be turned off in Settings
- **`librepods-ctl`** commands to control a running instance (keyboard shortcuts, scripts)
- Single instance: launching LibrePods again just shows the existing window
- Keeps running when the desktop has no system tray instead of crashing
- Fedora installer (RPM)

## Install on Fedora

```bash
./linux-rust/packaging/fedora/install.sh
```

It installs the build dependencies, compiles with `cargo`, builds an RPM in `dist/` and installs it with `dnf`. Run it again after pulling changes to upgrade. Uninstall with `--uninstall`.

If your Fedora `rustc` is too old for the dependencies, install a recent toolchain with [rustup](https://rustup.rs); the script uses `~/.cargo/bin` automatically.

## Keyboard shortcuts

Bind these in *Settings → Keyboard → Custom Shortcuts* (GNOME) or *System Settings → Shortcuts → Add Command* (KDE):

| Command | Action |
|---|---|
| `librepods-ctl noise:toggle` | Noise Cancellation ⇄ Transparency |
| `librepods-ctl noise:next` | Cycle through all listening modes |
| `librepods-ctl noise:off` / `anc` / `transparency` / `adaptive` | Set a mode |
| `librepods-ctl ca:toggle` | Toggle Conversation Awareness |
| `librepods-ctl open` | Show the window |
| `librepods-ctl status` | Print mode and battery, e.g. `connected mode=anc left=80 right=75+ case=40` |

`librepods-ctl` is a small wrapper around `librepods --ctl <command>`.

## Tray icon on GNOME

GNOME needs the *AppIndicator and KStatusNotifierItem Support* extension to show the tray icon:

```bash
sudo dnf install -y gnome-shell-extension-appindicator
```

Then log out and back in, and enable it with `gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com`. Without a tray, `librepods-ctl open` brings the window back.
