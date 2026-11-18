# Desktop panels and dock auto-hide

## Final layout

- Top panel 47: always visible, full width, height 32, not floating.
- Bottom dock 23: icons-only task manager 26, centered, fit length, height 56,
  floating, automatic hiding.
- Task manager `General/unhideOnAttention=false`: background applications asking
  for attention must not reveal or keep the dock open. Normal notifications are
  not disabled.

## Auto-hide investigation and correction

The dock was already set to auto-hide in live state and saved configuration.
Plasma edit mode was false. KDE's task-manager default `unhideOnAttention=true`
can promote the panel to NeedsAttentionStatus, blocking auto-hide. The setting
was disabled on the dock's task widget, its configuration reloaded, and only the
bottom panel's visibility toggled from always-visible back to auto-hide to
refresh its hide state.

Verified live state: bottom dock `hiding=autohide`, task manager
`unhideOnAttention=false`; top bar remained unchanged. After Plasma's delayed
configuration flush, saved `PlasmaViews/Panel 23/panelVisibility` was 1 (auto-hide).
Visual confirmation that the dock actually hides is still needed from the user.

Keep the mouse away from the bottom edge and close any dock context menu or
preview popup when testing. Edit mode, hover/drag, an open popup, or attention
status can prevent hiding. If it remains stuck, investigate these states before
restarting Plasma. No Plasma restart was performed for this change.

## Files

- `~/.config/plasmashellrc`: panel visibility and dimensions.
- `~/.config/plasma-org.kde.plasma.desktop-appletsrc`: widget configuration.
- `~/.dotenv/plasma/mac-panels.js`: reusable native-panel setup, updated to set
  `unhideOnAttention=false` on the dock's icons-only task manager.

Backup before the correction:
`~/.config-backups/dock-autohide-20190308-131350/`.

No shortcuts, monitor scaling, tiling padding, pinned apps, or top-panel widgets
were changed. Stop Plasma before restoring cached config files from a backup.
