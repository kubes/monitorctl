# monitorctl

Brightness, contrast, gamma and night shift control for monitors on this machine.

Hardware brightness and contrast are sent to the monitor over DDC/CI with
`ddcutil`, so they move the real backlight. Gamma, software brightness and
colour temperature are written as X11 gamma ramps through RandR, which affects
only how the pixels are encoded.

## Install

```bash
sudo dpkg -i monitorctl_1.4.1_all.deb
```

Dependencies (`python3-gi`, `gir1.2-gtk-3.0`, `python3-xlib`, `ddcutil`) come
from the archive (`gir1.2-xapp-1.0` too, for the tray icon);
`sudo apt-get -f install` pulls any that are missing.

## Usage

A tray icon sits in the panel from login onward. Left click opens a popup with
the same controls as the window, right click opens a menu with **Toggle night
shift**, **Monitor Control…**, **Reset** and **Quit**, and scrolling on the icon
moves hardware brightness in steps of 5.

The popup follows the desktop shell theme, dark when the shell theme is dark, so
it matches the rest of the panel. The window keeps the ordinary application
theme.

For the full window, launch **Monitor Control** from the menu, or run
`monitorctl`.

| Control | Range | What it does |
| --- | --- | --- |
| Hardware brightness | 0-100 | Monitor backlight over DDC/CI |
| Contrast | 0-100 | Monitor contrast over DDC/CI |
| Software brightness | 0.2-1.0 | Dims the gamma ramp, below the backlight minimum |
| Gamma | 0.4-2.5 | Midtone response, 1.0 is untouched |
| Colour temperature | 1500-6500 K | 6500 K is neutral, lower is warmer and redder |
| Night shift | switch | Jumps to the night temperature and back to 6500 K |

Moving the temperature slider while night shift is on saves that value as the
night temperature. **Reset** returns everything except the DDC sliders to
neutral.

Command line:

```bash
monitorctl            # UI
monitorctl --tray     # tray icon, restore at start, watch for display changes
monitorctl --restore  # apply saved settings once and exit
monitorctl --daemon   # restore and watch, without a tray icon
monitorctl --toggle-night  # flip night shift and exit
```

## Hotkey

`Ctrl+Alt+N` toggles night shift, bound as a Cinnamon custom keybinding. Change
the key in Keyboard settings under Shortcuts, Custom Shortcuts, or rebind it
from a shell:

```bash
gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ binding "['<Primary><Alt>n']"
```

The hotkey writes the config and applies the ramp directly. Every open tray and
window watches the config file, so they follow along within a moment.

## Persistence

Settings are saved per output to `~/.config/monitorctl/config.json` as you move
each slider. `/etc/xdg/autostart/monitorctl-daemon.desktop` starts the tray 5
seconds after login, which restores the ramps and the DDC values, then watches
for RandR events and re-applies the ramps after a hotplug, mode change or
rotation. `--daemon` does the same without an icon, for a session with no
panel.

Start it in the current session without logging out:

```bash
setsid monitorctl --tray &
```

Only one watcher runs at a time, guarded by
`~/.config/monitorctl/daemon.lock`. A second tray still shows its icon and
controls, it just leaves the watching to the first.

## Limits

- X11 only. The gamma ramp side has no Wayland equivalent.
- Gamma tinting leaves pure white white; the warm shift is strongest in the
  midtones.
- If another program overwrites the ramp (Cinnamon Night Light, redshift,
  `xrandr --gamma`), no RandR event fires and the daemon will not notice. Turn
  Night Light off in Display settings, or rerun `monitorctl --restore`.
- A monitor that does not answer DDC/CI leaves the top two sliders disabled;
  check with `ddcutil detect`.

## Rebuilding

```bash
./build-deb.sh
```

Reads the version from `packaging/DEBIAN/control`, copies `monitorctl` into
`packaging/usr/bin/`, and writes `monitorctl_<version>_all.deb` beside it.
