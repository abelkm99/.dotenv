# Final keyboard, gesture, and scrolling mappings

This records the final choices from the setup conversation, not the intermediate
mappings that were later replaced. Checked against the active configuration when
this summary was prepared.

## 1. Modifier keys

### Mac keyboard through Deskflow

These mappings apply only while controlling Linux:

| Physical Mac key | Linux receives |
| --- | --- |
| Cmd | Ctrl |
| Ctrl | Ctrl |
| Option | Alt |

Normal keyboard behavior on the Mac itself is unchanged. Deskflow's Mac config
uses `[computer_bella] modifierSuper=ctrl`; the Mac's own computer entry keeps
`modifierSuper=super`.

### ThinkPad keyboard

| Physical ThinkPad key | Final behavior |
| --- | --- |
| Left Alt, next to Space | Ctrl — the “Cmd-position” key |
| Physical Ctrl | Remains Ctrl |
| Windows-logo key | Alt |

The physical mapping uses keyd with `[mac:C]`. The old app-specific keyd mapper
remains disabled.

## 2. System-wide shortcuts

The shortcut names below refer to the Mac keyboard while controlling Linux.

| Shortcut | Action |
| --- | --- |
| Cmd+Space | Open KDE search/KRunner |
| Ctrl+Shift+Cmd+4 | Open Spectacle's rectangular-area screenshot selector |
| Cmd+Tab | Cycle through windows |
| Cmd+Shift+Tab | The same window-switching action as Cmd+Tab |
| Ctrl+Right | Next window |
| Ctrl+Left | Previous window |
| Option+Tab | Next window |
| Option+Shift+Tab | Previous window |

Both Command+Tab combinations are assigned to KWin's
`Walk Through Windows (Reverse)` action, as explicitly requested. The action
accepts Ctrl+Tab, Ctrl+Shift+Tab, Meta+Tab, and Meta+Shift+Tab. Alt+Tab/Ctrl+Right
remain assigned to the forward action; Alt+Shift+Tab/Ctrl+Left remain reverse.

### Screenshot shortcut

Ctrl+Shift+Cmd+4 is restored for Spectacle's rectangular-area selector. Because
Mac Cmd and Ctrl both map to Linux Ctrl, the Linux bindings are Ctrl+$,
Ctrl+Shift+$, and Ctrl+Shift+4. These aliases handle Shift+4 producing a dollar
sign and KWin's consumed-Shift handling. Ctrl+Shift+4 (and forwarded Cmd+Shift+4)
therefore reach the same action. Native Meta+Shift+Print is also retained.
Press Escape to cancel selection. The old Meta+Ctrl-based aliases were replaced.

### How to cycle through more than two windows

Hold Cmd continuously and tap Tab repeatedly. Release Cmd only when the desired
window is selected. Releasing Cmd between presses can bounce between the
last-used windows.

### Trade-offs

- Ctrl+Tab is reserved globally for window switching, not normal in-app tab
  navigation.
- Ctrl+Left/Right switch windows instead of performing normal in-app word
  navigation.
- Because Cmd becomes Ctrl, Cmd+Left/Right also reach these Ctrl+arrow bindings.
- Cmd+Space opens the search launcher, but full file indexing is still disabled.
  Enabling lightweight filename-only indexing was proposed but not approved or
  applied.

## 3. Copy/paste and Ghostty

### Firefox and ordinary Linux apps

| Mac shortcut | Action |
| --- | --- |
| Cmd+C | Copy |
| Cmd+V | Paste |
| Cmd+A | Select all |
| Cmd+Z | The app's normal undo action |

These work by sending the corresponding Ctrl shortcuts; behavior ultimately
follows each application's normal Ctrl bindings.

### Ghostty

The requested aliases were added on top of Ghostty's standard Linux defaults.

| Mac shortcut | Ghostty action |
| --- | --- |
| Cmd+V | Paste without Shift |
| Cmd+Shift+V | Paste also works |
| Cmd+Shift+C | Copy |
| Cmd+N | New window |
| Cmd+T | New tab |
| Cmd+1 through Cmd+9 | Select tab 1 through 9 |
| Cmd+I | Split right |
| Cmd+O | Split down |

No Shift is needed for Cmd+V/N/T/I/O/1–9; capital letters above are notation only.

Important terminal behavior:

- Physical Ctrl+C remains the normal terminal interrupt.
- Cmd+C also sends Ctrl+C, so it interrupts rather than copies.
- Selecting text automatically copies it to the clipboard.
- Plain Tab is unchanged.
- Cmd+V uses Ghostty's `performable:ctrl+v=paste_from_clipboard` binding: paste
  text normally, but pass Ctrl+V through when the clipboard has no text format
  so Claude Code/Pi can handle image paste. Interactive image-paste confirmation
  is still needed; image-plus-text clipboards may select the text representation.
- Ctrl+I/O are consumed by Ghostty's split shortcuts rather than passed to
  terminal applications.
- The ThinkPad's Left Alt generates the same Ctrl-based shortcuts as the Mac's
  forwarded Cmd key. For example, Left Alt+V pastes and Left Alt+I splits right.

## 4. ThinkPad touchpad gestures

| Gesture | Action |
| --- | --- |
| Three fingers left/right | Switch workspaces |
| Three fingers up | Open Overview to pick a window |

Two workspaces were configured so sideways workspace switching has somewhere to
move. KDE's native four-finger gestures remain available.

The added three-finger-up helper:

- Triggers during movement, not after finger release.
- Recognizes a short upward movement, approximately 0.8 mm of additional
  normalized gesture movement after libinput recognizes the swipe.
- Requires three fingers and a clearly upward direction.
- Triggers only once per swipe.
- Is a one-shot Overview action, not a native finger-following animation.
- Reads only the ThinkPad's Elantech touchpad; it does not read keyboards or
  grab the touchpad.

Service: `thinkpad-overview-gesture.service` (user service).

## 5. Scrolling

| Input path | Final choice |
| --- | --- |
| ThinkPad touchpad | Natural scrolling on |
| Mouse through Deskflow | Linux client inversion off (`invertYScroll=false`); awaiting direction confirmation |
| Mouse directly connected to ThinkPad | Use separate per-device Mouse settings; Natural scrolling off for traditional wheel direction |

Deskflow's Linux config currently has `[client] invertYScroll=false`. The earlier
`true` setting was turned off after the user reported the remote mouse still
scrolled backwards on Linux only. The new direction still needs confirmation.
This setting affects all scrolling received through Deskflow, not just one
particular Mac mouse. It does not change local ThinkPad touchpad scrolling or
normal Mac-local scrolling.

A directly connected external mouse has not yet been configured. Once connected,
use System Settings → Mouse, select that mouse if offered, and adjust Natural
scrolling there—not under Touchpad.

## 6. Related permission decision

Deskflow has permanent KDE remote-control approval specifically for the named
application `org.deskflow.deskflow`, not a blanket grant for unknown applications.
The app starts through `app-org.deskflow.deskflow.service`;
`deskflow-cable.service` is an alias. Two client restarts were tested successfully;
a full reboot after this permission change had not yet been tested.

## 7. Rectangle-style window management (native KDE)

Configured using KWin's built-in shortcuts, without installing an extension or
background helper. These are additions; existing native KDE shortcuts remain.

On the Mac keyboard while controlling Linux:

| Shortcut | Action |
| --- | --- |
| Ctrl+Option+Left / Right | Snap to left / right half |
| Ctrl+Option+Up / Down | Snap to top / bottom half |
| Ctrl+Option+Enter | Toggle maximize / restore |
| Ctrl+Option+Shift+Enter | Restore window |
| Ctrl+Option+Shift+Up / Down | Snap to top / bottom half (additional aliases) |
| Ctrl+Option+U / I | Snap to top-left / top-right quarter |
| Ctrl+Option+J / K | Snap to bottom-left / bottom-right quarter |
| Ctrl+Option+Shift+Left / Right | Move to previous / next monitor |
| Ctrl+Option+E | Open custom tiling-layout editor |

Linux receives Ctrl+Alt for Ctrl+Option. On the ThinkPad, the equivalent is
physical Ctrl+Windows-logo key, since the Windows-logo key maps to Alt. Mac
Cmd+Option produces the same Linux modifiers under the current Deskflow mapping.

The initial Up=maximize / Down=restore assignment was superseded: the user
wanted Up/Down to snap to top/bottom halves. The correction was applied live and
verified; backup: `~/.config-backups/vertical-halves-shortcuts-20261117-071019/`.
After Ghostty still received Ctrl+Alt+arrows for its built-in pane navigation,
the tiling bindings were reapplied with `setForeignShortcutKeys`. Unlike the
low-level `setShortcut` API, this sends `yourShortcutsChanged` to the running
application. Assigned keys were verified unchanged. A user keypress test is still
needed to confirm KWin now intercepts the shortcut; Ghostty's pane-navigation
bindings were not removed. Backup:
`~/.config-backups/kwin-tiling-live-notification-20261117-071445/`.

A reported right-side window gap is still awaiting visual clarification. KWin's
custom tile layouts have padding=4; no padding or display scaling was changed.

Ctrl+arrow window switching, both Cmd+Tab shortcuts, KRunner search, screenshots,
and the Ghostty config were not changed by this tiling setup. The new shortcuts
were checked for conflicts, applied live, and verified in both runtime state and
persisted configuration. Physical keypress/window-placement tests remain for the
user; no active work window was moved automatically during setup.

Backup before these additions:
`~/.config-backups/rectangle-style-tiling-20261117-070724/` (includes both the full
shortcut config and targeted before-state JSON for rollback).

## Configuration locations

- ThinkPad keyd source: `~/.dotenv/keyd/default.conf`
- Installed keyd config: `/etc/keyd/default.conf`
- Ghostty config: `~/.dotenv/ghostty/config` (used through `~/.config/ghostty/`)
- KDE global shortcuts: `~/.config/kglobalshortcutsrc`
- KDE per-device input settings: `~/.config/kcminputrc`
- Touchpad helper source/service/rule: `~/.dotenv/plasma/thinkpad-overview-gesture.*`
  and `~/.dotenv/plasma/71-thinkpad-overview-gesture.rules`
- Linux Deskflow config: `~/.config/Deskflow/Deskflow.conf`
- Mac Deskflow config: `~/Library/Deskflow/Deskflow.conf` on the Mac
- Deskflow setup notes: `~/Documents/deskflow-usb-setup/README.md`

## Main principle

Cmd becomes Ctrl for Linux. Ghostty has explicit aliases for the particular
Mac-style shortcuts requested. The Mac's own keyboard behavior is unchanged.
