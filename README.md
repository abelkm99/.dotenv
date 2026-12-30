# Bella's managed dotfiles

This is the existing `abelkm99/.dotenv` repository on branch `main`. It holds
selected configuration, not the whole home directory or `~/.config`.

## Live configurations

These paths are already symlinked to this repository. Editing either side changes
the same files, so Git sees the edits without a sync step:

| Live path | Repository source |
| --- | --- |
| `~/.config/nvim` | `nvim/` |
| `~/.config/ghostty` | `ghostty/` |
| `~/.config/rex` | `rex/` |
| `~/.config/openlogi/config.toml` | `openlogi/config.toml` |
| `~/.config/wezterm` | `wezterm/` |
| `~/.config/starship.toml` | `starship.toml` |

### Adding a new app

Every new user config goes in as a symlink, never a copy. Move the live
folder into the repository and link it back:

```sh
mv ~/.config/APP ~/.dotenv/APP
ln -s ~/.dotenv/APP ~/.config/APP
```

Git tracks everything not listed in `.gitignore`, so check `git status` for
secrets, locks, or caches before committing, and ignore those there.

Then add a row to the table above. On the other machine, after pulling, run only
the `ln -s` line (move or delete any existing `~/.config/APP` first). Exceptions
are files that may hold secrets or that an app rewrites wholesale; see `~/.zshrc`
below and the snapshots section. OpenLogi links only `config.toml`, because its
folder also holds the running agent's sockets, locks, and backups.

The gesture user service is also linked to
`plasma/thinkpad-overview-gesture.service`; its compiled binary is not tracked.

`~/.zshrc` is intentionally not symlinked because the live shell file may contain
local environment variables or secrets. Keep `zsh/zshrc` as a sanitized source
copy only, and merge shell changes manually.

## Source copies and snapshots

- `keyd/default.conf`: source matching installed `/etc/keyd/default.conf`.
- `plasma/`: native panel setup, gesture source/service, and narrow udev rule.
- `plasma/config/`: current KDE preference snapshots; see its README for removed
  runtime data and machine-specific settings. These are not live symlinks.
- `plasma/system/`: source copy of the installed AC-only keep-awake logind drop-in.
- `deskflow/`: sanitized scroll preferences and modifier documentation, not the
  real Deskflow identity/configuration store.
- `docs/setup/`: current keyboard/gesture, panel, and power-management notes.

System source copies need explicit administrator installation; editing them in
Git does not modify `/etc`. KDE snapshot files likewise need careful merging and
application-specific reloads. This refresh does not add symlinks or apply settings.
KDE writes some files atomically and caches others; do not blindly symlink or
replace its entire state directory.

## Review changes

```sh
cd ~/.dotenv
git status --short
git diff
git diff -- ghostty/config
```

New files appear as untracked; `git diff` alone does not show their contents.
Review them before selectively staging. No commit or push is part of a sync.

## Privacy boundaries

Do not add SSH keys, Deskflow TLS keys/certificates or restore tokens, portal
permission databases, clipboard history, browser profiles, client documents,
project/demo data, logs, caches, or shell history. The installed Deskflow files
and `~/.local/state/Deskflow.state` must remain outside this repository.

Panel snapshots retain display/activity identifiers and the wallpaper reference,
so they describe this ThinkPad and need adaptation elsewhere. The wallpaper file
itself is not copied.

Before the current refresh, existing dotfile content was backed up outside Git:
`~/.config-backups/dotenv-sync-20190308-222940/dotenv-before.tar`.
