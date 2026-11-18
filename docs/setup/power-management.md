# Keep awake only when plugged in

## Final decision

| Power source | Closing the lid | Inactivity |
| --- | --- | --- |
| Plugged into AC | Do nothing / remain awake | No automatic sleep |
| Battery | Sleep | Normal automatic sleep at KDE's default idle timeout |
| Low battery | Sleep | Normal automatic sleep at KDE's default idle timeout |

The earlier decision to disable automatic sleep on battery was superseded by the
user's clarification: keep-awake behavior applies only when plugged in.

Screen locking, fingerprint authentication, and remote lock/unlock are unchanged.
Manual sleep remains available. Critical-battery protection remains at KDE's
defaults. Remote access will not work while the laptop is asleep on battery;
keep it plugged in for unattended remote use. Unplugging with the lid closed may
put it to sleep. Keep ventilation clear and do not put an awake laptop in a bag.

## KDE / PowerDevil

Installed user config: `~/.config/powerdevilrc`.
Current source snapshot: `../../plasma/config/powerdevilrc`. Merge these groups
into an existing config rather than overwriting unrelated settings.

In subgroup `SuspendAndShutdown`:

- AC: `AutoSuspendAction=0`, `LidAction=0` (do nothing).
- Battery and LowBattery: `AutoSuspendAction=1`, `LidAction=1` (sleep).
- Battery and LowBattery:
  `InhibitLidActionWhenExternalMonitorPresent=false`, so a connected external
  monitor does not suppress battery-powered lid-close sleep.
- Idle timeouts are not overridden; KDE's normal defaults apply on battery.

After changing settings, reload both configuration and active profile:

```sh
qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
  org.kde.Solid.PowerManagement.reparseConfiguration
qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
  org.kde.Solid.PowerManagement.loadProfile true
```

Important: reparseConfiguration alone did not update the live lid action during
setup. loadProfile(true) was also required.

## System fallback / systemd-logind

Installed drop-in:
`/etc/systemd/logind.conf.d/90-remote-laptop-no-auto-sleep.conf`.
Current source: `../../plasma/system/90-remote-laptop-no-auto-sleep.conf`.

```ini
[Login]
HandleLidSwitch=suspend
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
IdleAction=ignore
```

KDE takes responsibility for lid handling in the graphical session, including
battery-powered lid-close sleep with an external monitor connected. Logind's
docked fallback remains its usual ignore behavior; the undocked fallback sleeps
on battery and ignores lid close on external power. KDE, not logind's global
idle handler, controls battery idle sleep.

The drop-in was applied using an admin authentication popup and
`systemctl reload systemd-logind.service`. No desktop logout, logind restart,
sleep-target masking, or extra background helper was used.

## Verification

- Saved AC idle/lid actions: 0 / 0.
- Saved Battery and LowBattery idle/lid actions: 1 / 1.
- Active profile was AC, and its live lidAction() returned 0.
- Live logind properties matched the policy above.
- Settings persist on disk. A full reboot, physical lid-close/long-idle test,
  and unplugging/battery test have not yet been performed after this correction.

Backup before the AC-only correction:
`~/.config-backups/ac-only-no-sleep-20190305-070921/`.

Backup before any power-management changes:
`~/.config-backups/no-automatic-sleep-20190305-065940/`.
Before initial setup, powerdevilrc was absent and logind's effective undocked lid
policy was `suspend`.
