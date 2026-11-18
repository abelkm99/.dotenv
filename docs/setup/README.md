# Current setup decisions

- `keyboard-and-gesture-mappings.md`: final Ctrl-based modifier architecture,
  Ghostty paste/window/tab/split bindings, global search/screenshot/window
  switching, native tiling, and gestures.
- `desktop-panels.md`: top status bar and bottom auto-hide dock, including the
  disabled attention-triggered dock reveal.
- `power-management.md`: keep awake only on AC; normal battery sleep.

These notes were refreshed from `~/Documents/new OS setup/`; the repo copies are
independent files, not links. The power note's source references point to the
current snapshots in this repo. Update both locations deliberately if retaining
both sets of notes.

## Current status and limits

- Current linked Ghostty/Neovim/WezTerm/Starship/Zsh configs are already the repo
  sources. No additional linking was performed during this refresh.
- Root keyd/udev/logind source copies match installed files.
- Current KDE on-disk preferences are in `../../plasma/config/`. Some are partial
  sanitized snapshots or contain machine-specific IDs; read their README before
  applying them. No live KDE settings were reapplied during the refresh.
- The live input config currently records repeat delay 300 ms / rate 35 Hz. This
  differs from the older 200 ms / 60 Hz conversation preference; current values
  were preserved, not silently changed.
- Screenshot shortcut still uses Spectacle, with image copy enabled and quit
  after save/copy/export. No background preloading service was enabled. Tests
  measured about 1.23 s cold and 0.63–0.75 s warm, not instant capture.
- The Rust overlay was only discussed/API-inspected. The user requested stopping;
  no Rust project or toolchain was installed.
- Image paste uses Ghostty's performable Ctrl+V binding. User confirmation of the
  image-paste path is still needed; mixed image+text clipboard formats may choose
  text. Text paste remains configured normally.
- Native tiling bindings were reapplied using live shortcut-change notifications
  after Ghostty received the arrow keys. Physical confirmation, the right-side
  gap report, and dock hiding behavior remain open checks—not proven resolved.
- File indexing has not been enabled.

The original backup, private client/demo data, SSH credentials, Deskflow identity
and restore tokens, and portal permission databases are deliberately not copied
into the dotfiles repo. No commits or pushes were made as part of this refresh.
