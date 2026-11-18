# Sanitized Deskflow preferences

`linux-scroll.conf` contains only the current Linux client vertical-scroll
preference. It is a partial snippet: merge the setting into the existing
`~/.config/Deskflow/Deskflow.conf`; do not replace that file. It applies to all
remote scroll input, not one particular Mac device. ThinkPad touchpad natural
scrolling and Mac-local scrolling are separate and unchanged.

The Mac's `[computer_bella] modifierSuper=ctrl` maps Cmd to Linux Ctrl only while
controlling this laptop. The other modifier mappings remain Ctrl→Ctrl,
Alt/Option→Alt, Shift→Shift. The Mac's own computer entry retains Super/Cmd.
Those modifier facts are documented here without copying the Mac configuration
or its connection identities.

The helper, stable-identity service, and secure lock/unlock scripts are maintained
separately in `~/Documents/deskflow-usb-setup`. The current startup unit is
`app-org.deskflow.deskflow.service`; `deskflow-cable.service` is an alias.

Do not copy the real Deskflow configuration/state directories into this repo:
TLS keys, trusted identities, and portal restore tokens are deliberately excluded.
The named KDE permission grant is machine state, not a portable config file.
