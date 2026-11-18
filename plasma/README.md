# Native Mac-like Plasma panels

`mac-panels.js` converts the existing bottom icons-only task panel into a centered,
floating, fit-content, auto-hiding dock (56 logical pixels high). It moves the
existing launcher, pager, status tray, clock, and show-desktop widgets into a
32-pixel, full-width, always-visible top bar, adding a global application menu
(where apps support it) and an expanding spacer. Existing app pins and tray
settings are preserved by moving widgets, not recreating them.

Both panels stay on the original panel's display. This uses native Plasma 6
panels, not Latte Dock or another daemon; macOS-style magnification is not added.

Apply from a shell:

```sh
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(< ~/.dotenv/plasma/mac-panels.js)"
```

The script finds the bottom icon-task panel and reuses its marked top bar when
run again. Panels have `General/MacStyleRole` markers for this purpose.
Live layout settings are stored in:

- `~/.config/plasma-org.kde.plasma.desktop-appletsrc`
- `~/.config/plasmashellrc`

The original setup is backed up in:
`~/.config-backups/plasma-panels-20190304-201833/`
including a serialized `layout-before.js` export.

To restore the original config files, save work first, stop the Plasma shell,
copy both original files from that backup into `~/.config/`, then start the shell
again. Do not overwrite these files while Plasma is running; it may overwrite
the restoration with cached settings.

```sh
backup="$HOME/.config-backups/plasma-panels-20190304-201833"
systemctl --user stop plasma-plasmashell.service
cp -a "$backup/plasma-org.kde.plasma.desktop-appletsrc" "$backup/plasmashellrc" "$HOME/.config/"
systemctl --user start plasma-plasmashell.service
```

To adjust visually: right-click an empty part of either panel and enter edit
mode. The bottom panel uses Auto Hide, Floating, Center, and Fit Content.

The dock's icons-only task manager now has `General/unhideOnAttention=false`.
Background apps asking for attention must not keep the whole dock visible.
The setup script applies this preference too. Edit mode, mouse hover, a drag,
or a dock popup can still hold the panel open. Settings were verified live;
visual auto-hide confirmation remains in the setup notes.

## Current KDE settings and setup notes

`config/` contains refreshed preference snapshots for shortcuts, input, fonts,
workspace/tile layouts, panels, screenshots, and power management. These are
copies, not newly installed symlinks. Its README identifies stripped runtime
state and machine-specific IDs. `system/` contains the installed logind policy:
remain awake on AC; normal battery lid/idle sleep is enabled in PowerDevil.

See `../docs/setup/` for the current mappings and outstanding physical checks.
The files under `~/Documents/new OS setup/` were copied there at refresh time;
future edits to those external documents do not automatically update Git.

## Three-finger swipe up for Overview

KWin's built-in upward Overview gesture uses four fingers. The small
`thinkpad-overview-gesture.c` helper adds three-finger swipe up, invoking the
existing `Overview` action over the user's D-Bus session during upward movement,
once the direction is clear (about 0.8 mm), rather than waiting for finger release.
It fires only once per swipe, including its end event. This reduces activation
latency but is still a discrete action, not native finger-following animation.
Three/four-finger native gestures remain available; sideways three-finger
workspace switching is unchanged. The workspace layout must remain one row
(otherwise KWin's built-in vertical workspace gestures could also react).

The helper opens only the Elantech touchpad through its stable by-path device
link, validates its device name, and never grabs it or generates keyboard
input. It does not read keyboards. The root-owned udev rule
`/etc/udev/rules.d/71-thinkpad-overview-gesture.rules` gives the active local user
access only to this touchpad via `uaccess`, without joining the broad `input`
group. The user service starts at graphical login and restarts if the device
must be reopened.

Build/install (libinput and GLib development files are already installed):

```sh
cc -D_GNU_SOURCE -std=c11 -O2 -Wall -Wextra -Werror \
  ~/.dotenv/plasma/thinkpad-overview-gesture.c \
  -o ~/.local/bin/thinkpad-overview-gesture \
  $(pkg-config --cflags --libs libinput gio-2.0) -lm
~/.local/bin/thinkpad-overview-gesture --self-test
```

Service source: `thinkpad-overview-gesture.service`, linked into
`~/.config/systemd/user/`. Root udev-rule source:
`71-thinkpad-overview-gesture.rules`. Changes to the root rule require
administrative authentication and a udev rule reload/device change event.

```sh
systemctl --user status thinkpad-overview-gesture.service
journalctl --user -u thinkpad-overview-gesture.service -n 20
# Disable the added gesture without affecting KDE's native gestures:
systemctl --user disable --now thinkpad-overview-gesture.service
```

The recognizer self-test checks upward motion, finger count, diagonal/horizontal
rejection, downward motion, short gestures, cancelled gestures, and exactly one
activation per swipe. The user confirmed the short-flick sensitivity was much
more responsive. A fresh physical check is still appropriate after changing the
helper, input device, or compositor.
