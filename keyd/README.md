# Current ThinkPad keyboard mapping

This is the current Ctrl-based setup, not the older Super-based experiment.

| ThinkPad physical key | Linux modifier |
| --- | --- |
| Left Alt (Command position) | Ctrl |
| Physical Ctrl | Ctrl, unchanged |
| Left Windows-logo key | Alt |

`default.conf` is the source copy of `/etc/keyd/default.conf`. The running system
uses a root-owned copy, not a symlink. Source and installed versions were checked
and synchronized during the dotfiles refresh.

The active layout uses `[mac:C]`. KDE's XKB Alt/Win swap must stay disabled.
These physical-key mappings do not remap Deskflow's portal-injected input.
Deskflow separately maps Mac Cmd to Ctrl while controlling Linux; Mac-local
keyboard behavior is unchanged.

## Ghostty and applications

Ordinary apps use their standard Linux Ctrl shortcuts. Ghostty adds the requested
Ctrl-based aliases: V for paste, N/T for window/tab, I/O for splits, and 1–9 for
tabs. Its performable Ctrl+V binding pastes text, or passes the chord through for
image-only clipboards so Pi/Claude Code can handle image paste. Clipboard content
containing both text and images may select text instead.

Physical Ctrl+C and forwarded Cmd+C remain terminal interrupts. Copy in Ghostty
is Ctrl+Shift+C; selecting text also copies it. Ctrl+I/O are consumed by Ghostty
for splits; physical Tab is unchanged. Cmd+Z is not specially translated to
terminal undo: it sends Ctrl+Z, normally job suspension in a shell.

System-wide Ctrl+Space opens KRunner. Ctrl+Tab and Ctrl+Left/Right are reserved for
window switching. See `../docs/setup/keyboard-and-gesture-mappings.md` for the
full current screenshot and tiling bindings.

## Services and legacy files

- System `keyd.service`: enabled for physical key positions.
- User `keyd-application-mapper.service`: **disabled**.
- `app.conf` and `keyd-application-mapper.service` in this directory are legacy
  rollback material only. Do not enable them with this current setup. Some old
  links may remain on disk, but the mapper is not part of the active mapping.

Keyd was installed under `/usr/local` from `~/.local/src/keyd` (2.6.0,
commit f564288). The account's `keyd` group membership is privileged; no broad
`input` group membership is needed for the touchpad gesture helper.

## Apply a deliberate source change

Back up the installed configuration first, then use administrator approval:

```sh
pkexec install -m 644 "$HOME/.dotenv/keyd/default.conf" /etc/keyd/default.conf
pkexec /usr/local/bin/keyd reload
```

Do not replace working live settings just to refresh the repository; refreshes
copy the current installed version back into this source file instead.

Inspect the running service with `systemctl status keyd` and
`journalctl -u keyd -n 30`. Emergency stop: hold Backspace + Escape + Enter.
