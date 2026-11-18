# Current KDE preference snapshots

These are copies of current on-disk preferences, not live symlinks and not an
automatic restore package. No running settings were changed to generate them.

## Contents

- `kglobalshortcutsrc`: current native shortcuts, including KRunner, screenshots,
  window cycling, and corrected top/bottom-half tiling.
- `powerdevilrc`: stay awake on AC; normal lid/idle sleep on battery.
- `kcminputrc`: actual current keyboard repeat and touchpad/TrackPoint preferences.
  At refresh the live repeat was **300 ms / 35 Hz**, despite an older chat
  preference of 200 ms / 60 Hz. The refresh preserves live values; it does not
  silently reset them to an old decision.
- `kxkbrc`: current XKB options (no second Alt/Win swap).
- `kdeglobals`: current fonts, colors, ordinary editing shortcuts, and animation
  preference. The derived color-scheme hash was omitted.
- `kwinrc`: current workspace and custom tile layout configuration. Desktop and
  monitor IDs and Xwayland scale are machine-specific. An absent magnifier
  InitialZoom setting uses the normal default 1×.
- `plasmashellrc`: only the active bottom/top panel view groups, without old panel
  entries or update/migration history.
- `plasma-org.kde.plasma.desktop-appletsrc`: panel/widget setup and wallpaper
  references; desktop icon geometry, dialog/popup sizes, and screen-mapping cache
  were omitted. The wallpaper image is not included.
- `spectaclerc`: capture/clipboard/quit preferences only; no last screenshot path,
  viewer-window geometry, or other recent-use state.

## Applying later

Back up the destination and merge only intended settings. These files include
host-specific IDs and partial configurations; do not replace a fresh machine's
whole config directory with them.

PowerDevil needs both `reparseConfiguration` and `loadProfile(true)` for a live
reload. Global shortcut edits from another process should use KGlobalAccel's
`setForeignShortcutKeys` so the owning app receives the change notification.
Native panel config-file restores require stopping Plasma before copying cached
files, then starting it again; `../mac-panels.js` is the reusable layout setup.
System files under `../system/` require explicit administrator installation.

`../../docs/setup/` contains the detailed current decisions, pending physical
checks, and known limitations. Updating these snapshots is separate from editing
the already-symlinked Ghostty/Neovim/Zsh configs.
