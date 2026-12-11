<p align="center">
  <img src="assets/docs/banner.png" alt="Sumi (墨) — niri · wayland · dark minimal" width="100%">
</p>

# Sumi (墨)

Custom Wayland rice for **niri** — *Black + crimson / sumi-e minimal* aesthetic:
pure black surfaces, monospace typography, Japanese ink-wash animations, and a single
crimson accent derived dynamically from the wallpaper via [matugen](https://github.com/InioX/matugen).

## Showcase

![Clean desktop — niri + waybar](assets/docs/desktop-clean.png)

| Terminal (`kitty` + `fastfetch` + `btop`) | Launcher (`sumi-menu`) |
|:---:|:---:|
| ![Terminal](assets/docs/desktop-terminal.png) | ![Launcher](assets/docs/desktop-launcher.png) |

| Lockscreen (`hyprlock`) | Login (`SDDM`) |
|:---:|:---:|
| ![Lockscreen](assets/docs/lock-hyprlock.png) | ![Login SDDM](assets/docs/login-sddm.png) |

## Features

- **OLED Dark / Rice-Paper Light Toggle (`sumi-mode`)** — one click on the bar (`󰖔` / `󰖨`) or `Mod+Shift+T` switches wallpaper (diagonal ink-wave transition), window borders, ink close-shader rim, terminal opacity, lockscreen background, and lock intro automatically.
- **Custom GLSL Ink Animations (`niri`)** — organic 3-octave fBm ink-bloom open/close window shaders paired with scroll-unroll `cubic-bezier` workspace and column motion.
- **Native Animated Wayland UI (`Gtk3 + GtkLayerShell`)** — smooth `fade + lift` animations across `sumi-menu` (app launcher with Sumi-tinted monochrome icons + dmenu), `sumi-power` (3×2 OLED session menu), `sumi-calendar` (with persistent daily notes), `sumi-ai-popup`, and `sumi-notifyd` (slide/fade notifications with ink countdown bar, hover pause, and click-to-focus sender window in `niri`).
- **Slow Meditative Sumi-e Screensaver (`sumi-screensaver`)** — draws the painting slowly on pure `#000000` over ~68 s when idle, holds, fades to black, and loops until any input dismisses it.
- **Live AI Quota Monitor (`sumi-ai-quota` + `sumi-ai-popup`)** — sits beside the clock showing live 5h/weekly usage for Antigravity (`agy usage`) and Claude Code CLI (OAuth `/usage`), plus local Claude Code & OpenCode token stats.
- **End-to-End OLED + Crimson Theming** — Waybar, Kitty, Alacritty, Fish, Starship (crimson paintbrush prompt `󰃣 ❯`), Fastfetch (calligraphy brush Braille art), `btop`, `yazi`, GTK 3/4 + Nautilus (with custom obsidian `Sumi-Folders` icons), Firefox (`userChrome.css`), Hyprlock, and Qt6 animated SDDM theme.

## Ink Animations (Sumi-e)

### Window Open / Close Shader (`niri`)

Windows open and close by **dissolving like wet ink on paper** (custom GLSL fBm reveal
shader in `niri/sumi-animations.kdl`) with fluid scroll-unroll bezier curves.

![Sumi-e ink window animation in niri](assets/docs/ink-animation.gif)

<sub>[Watch full 1080p 60fps clip (MP4)](assets/docs/ink-animation.mp4)</sub>

### Lockscreen Ink-Drawing Intro (`sumi-lock`)

Triggering `sumi-lock` plays a full-screen sumi-e brushstroke intro (`mpvpaper` overlay)
matched to the current theme (OLED black or rice paper) before handing off seamlessly to `hyprlock`.

![Sumi-e lockscreen ink-drawing animation](assets/docs/lock-animation.gif)

<sub>[Watch full 1080p 60fps clip (MP4)](assets/docs/lock-animation.mp4)</sub>

## Stack

| Component        | Tool |
|------------------|------|
| Compositor       | `niri` (Wayland) |
| Bar              | `waybar` (3 floating OLED islands + crimson hairline) |
| Launcher / Menus | `sumi-menu` (animated OLED + Sumi monochrome icons) / `fuzzel` |
| Notifications    | `sumi-notifyd` (custom animated D-Bus daemon) / `dunst` |
| Wallpaper        | `awww` (`swww`) + `mpvpaper` (live loop, lock intro & screensaver) |
| Lockscreen       | `hyprlock` (fallback: `swaylock-effects`) |
| Display Manager  | `SDDM` (custom Qt6 QML theme `sddm/sumi`) |
| Power Menu       | `sumi-power` / `wlogout` |
| Color Engine     | `matugen` |
| Terminals        | `kitty`, `alacritty`, `starship` (`fish`) |
| System Tools     | `btop`, `fastfetch`, `yazi`, `cliphist`, `grim` + `slurp`, `hyprpicker` |
| Browser / Apps   | `Firefox` (`userChrome.css`), `GTK 3/4` (`Nautilus` + `Sumi-Folders`) |

## Utilities & Bar Modules

| Script / Module | Trigger | What it does |
|-----------------|---------|--------------|
| `sumi-menu --apps` | `Mod+Space` / `Mod+D` | Animated OLED app launcher with monochrome Sumi-tinted `arcticons-dark` icons |
| `sumi-utils` | `墨` (bar left) / `Mod+Shift+U` | Quick hub: region/full screenshot, `hyprpicker`, clipboard history, wallpaper picker, power profiles, `btop`, calendar, keybind cheatsheet |
| `sumi-mode` | `󰖔`/`󰖨` (bar left) / `Mod+Shift+T` | Toggle OLED dark (`#000000`) ↔ rice-paper light mode across wallpaper, `niri`, `kitty`, and `hyprlock` |
| `sumi-calendar` | Clock click / `Mod+Shift+C` | Floating Wayland calendar with ISO week number, marked dates, and persistent daily notes (`~/.local/share/sumi/calendar-notes.json`) |
| `sumi-ai-quota` / `sumi-ai-popup` | Quota pill (beside clock) | Live 5h & weekly AI usage bars (Antigravity + Claude Code CLI + OpenCode); right-click forces instant refresh |
| `sumi-ai` | `󰚩` (bar right) / `Mod+I` | Quick AI menu: one-shot `agy -p` (auto-copies answer), floating `agy`, `agy -c`, `opencode`, `claude`, and clipboard analysis |
| `sumi-bluetooth` | `󰂯`/`󰂱` (bar right) | Compact icon-only indicator (device + battery in tooltip); click opens animated Bluetooth manager, right-click toggles adapter power |
| `sumi-power` | `` (bar right) / `Mod+Escape` | Animated 3×2 OLED session menu (`L` lock, `E` logout, `U` suspend, `H` hibernate, `R` reboot, `S` shutdown) |
| `sumi-notifyd` | `systemd --user` | Animated OLED notification daemon with ink countdown bar, hover pause, and click-to-focus sender window in `niri` |
| `sumi-screensaver` | `swayidle` (300 s) | Slow meditative sumi-e ink screensaver on pure `#000000` |
| `sumi-lock` | `Mod+L` / `swayidle` (600 s) | Stops screensaver, plays sumi-e brushstroke intro, and locks with `hyprlock` |
| `wall` / `sumi-wall-live` | `Mod+Ctrl+W` / CLI | Static wallpaper (`awww` diagonal wave + `matugen`) or live falling-petals loop (`mpvpaper`) |

## Keybindings (`niri/sumi-binds.kdl`)

### Apps & Sumi Menus

| Keybind | Action |
|---------|--------|
| `Mod + Return` | Open `kitty` |
| `Mod + Shift + Return` | Open `alacritty` |
| `Mod + Space` / `Mod + D` | App launcher (`sumi-menu --apps`) |
| `Mod + B` | Firefox |
| `Mod + E` | Files (`nautilus`) |
| `Mod + I` | AI quick launcher (`sumi-ai`) |
| `Mod + Shift + U` | Utilities hub (`sumi-utils`) |
| `Mod + Shift + C` | Calendar & daily notes (`sumi-calendar`) |
| `Mod + Shift + T` | Toggle OLED dark / rice-paper light (`sumi-mode`) |
| `Mod + C` | Clipboard history (`cliphist` + `sumi-menu`) |
| `Mod + Ctrl + W` | Wallpaper picker (`wall -p`) |
| `Mod + P` | Color picker (`hyprpicker -a`) |
| `Mod + Shift + S` | Region screenshot → copy + save to `~/Pictures/Screenshots` |
| `Mod + Shift + B` | Hide / show `waybar` |
| `Mod + L` | Lock screen (`sumi-lock`) |
| `Mod + Escape` / `Mod + Backspace` | Power menu (`sumi-power`) |
| `Mod + A` | Toggle `niri` overview |

### Windows, Columns & Workspaces

| Keybind | Action |
|---------|--------|
| `Mod + Q` | Close window |
| `Mod + T` | Toggle floating |
| `Mod + M` / `Mod + F` | Maximize column / Fullscreen window |
| `Mod + Arrows` | Focus column / window |
| `Mod + Ctrl + Arrows` | Move column / window |
| `Mod + Shift + Arrows` | Resize column width / window height (`±10%`) |
| `Mod + [` / `Mod + ]` | Consume or expel window left / right |
| `Mod + ,` / `Mod + .` | Consume / expel window into column |
| `Mod + 1..9` / `Mod + Wheel` | Switch workspace |
| `Mod + Ctrl + 1..0` | Move column to workspace |
| `Print` / `Ctrl+Print` / `Shift+Print` | Screenshot (interactive / window / screen) |

## Requirements

Built and tested on **Arch Linux / CachyOS** against **`niri 26.04 (8ed0da4)`**.

| Package | Source | Purpose |
|---------|--------|---------|
| `niri` | `pacman` (`extra`) | Scrollable-tiling Wayland compositor |
| `waybar` | `pacman` (`extra`) | Top status bar (3 floating OLED islands) |
| `matugen` | `pacman` (`extra`) | Wallpaper-driven color palette generator |
| `awww` | `pacman` (`extra`) | Static wallpaper daemon with diagonal wave transitions (replaces `swww`) |
| `mpvpaper` | `CachyOS` / `AUR` | Video overlay for live wallpaper, lock intro & slow screensaver |
| `hyprlock` | `pacman` (`extra`) | Wayland lockscreen |
| `swaylock-effects` | `CachyOS` / `AUR` | Fallback lockscreen when `hyprlock` is absent |
| `swayidle` | `pacman` (`extra`) | Idle manager (screensaver → lock → monitor off) |
| `sddm`, `qt6-declarative`, `qt6-multimedia`, `qt6-svg` | `pacman` (`extra`) | Display manager & Qt6 QML/video modules for `sddm/sumi` |
| `gtk-layer-shell`, `python-gobject`, `python-cairo` | `pacman` (`extra`) | Native animated Wayland popups (`sumi-menu`, `sumi-power`, `sumi-notifyd`, `sumi-calendar`, `sumi-ai-popup`) |
| `ttf-jetbrains-mono-nerd` | `pacman` (`extra`) | Monospace font & Nerd Font glyphs across bar, menus, and terminals |
| `arcticons-icon-theme` | `AUR` | Monochrome `arcticons-dark` icons tinted by `sumi-menu` & `fuzzel` |
| `kitty`, `alacritty` | `pacman` (`extra`) | Terminals (`kitty` primary, `alacritty` secondary) |
| `fish`, `starship` | `pacman` (`extra`) | Interactive shell and prompt |
| `btop`, `fastfetch` | `pacman` (`extra`) | System monitor & terminal fetch |
| `yazi` *(optional)* | `pacman` (`extra`) | Terminal file manager (theme linked by `install.sh`) |
| `cliphist`, `wl-clipboard` | `pacman` (`extra`) | Wayland clipboard history & copy/paste (`wl-copy` / `wl-paste`) |
| `grim`, `slurp`, `hyprpicker` | `pacman` (`extra`) | Area/screen screenshots and hex color picker |
| `playerctl`, `brightnessctl`, `power-profiles-daemon` | `pacman` (`extra`) | Media controls, laptop backlight, and power profile switching |
| `bluez-utils`, `libnotify`, `pwvucontrol` | `pacman` (`extra` / `CachyOS`·`AUR`) | `bluetoothctl`, desktop notifications (`notify-send`), and audio mixer |
| `ffmpeg` | `pacman` (`extra`) | Frame extraction for live wallpaper theming (`sumi-wall-live`) |
| `nautilus`, `firefox` | `pacman` (`extra`) | File manager (GTK4 + `Sumi-Folders`) and browser (`userChrome.css`) |
| `fuzzel`, `dunst`, `wlogout` *(fallbacks)* | `pacman` / `CachyOS`·`AUR` | Optional fallbacks for `sumi-menu`, `sumi-notifyd`, and `sumi-power` |

Install everything on Arch / CachyOS with `paru`:

```sh
paru -S --needed \
  niri waybar matugen awww mpvpaper hyprlock swaylock-effects swayidle \
  sddm qt6-declarative qt6-multimedia qt6-svg \
  gtk-layer-shell python-gobject python-cairo ttf-jetbrains-mono-nerd \
  arcticons-icon-theme kitty alacritty fish starship btop fastfetch yazi \
  cliphist wl-clipboard grim slurp hyprpicker playerctl brightnessctl \
  power-profiles-daemon bluez-utils libnotify pwvucontrol ffmpeg \
  nautilus firefox fuzzel dunst wlogout
```

## Installation

```sh
git clone https://github.com/andrwvaz2/Sumi-Rice.git ~/sumi
~/sumi/install.sh
```

Optional — install the Qt6 animated SDDM login theme:

```sh
sudo ~/sumi/sddm/install-sddm.sh
```

Hook the startup script and layers in `~/.config/niri/config.kdl`:

```kdl
spawn-sh-at-startup "~/sumi/bin/sumi-start"
include "sumi-layout.kdl"
include "sumi-rules.kdl"
include "sumi-binds.kdl"
include "sumi-animations.kdl"
```

## Uninstall

`uninstall.sh` mirrors `install.sh`: it removes only symlinks pointing into `~/sumi`,
restores any `*.pre-sumi-*` backups, disables `sumi-notifyd.service`, removes `~/.cache/sumi`,
and moves Sumi-generated configs without a backup aside into `~/.config/sumi-backup-<timestamp>/`.
It never runs `sudo` or touches your personal files (such as calendar notes).

```sh
~/sumi/uninstall.sh --dry-run   # preview every action without changing anything
~/sumi/uninstall.sh             # interactive uninstall (prompts for confirmation)
~/sumi/uninstall.sh --yes       # non-interactive uninstall
```

If you also installed the SDDM theme, remove it manually:

```sh
sudo rm -rf /usr/share/sddm/themes/sumi /etc/sddm.conf.d/10-sumi.conf
```

## Usage

```sh
wall -p            # pick a wallpaper and re-theme the desktop
wall /path/to/img  # apply a specific wallpaper
sumi-wall-live     # start live falling-petals wallpaper loop

sumi-mode          # toggle OLED dark / rice-paper light mode
sumi-lock          # play sumi-e intro and lock screen (hyprlock)
sumi-screensaver   # start/stop slow sumi-e ink screensaver manually
sumi-power         # OLED power menu
```

### Screensaver (`sumi-screensaver`)

When the session sits idle, `swayidle` launches `sumi-screensaver` — a slow, meditative
sumi-e ink painting drawing itself on pure `#000000` (`mpvpaper` overlay, ~69 s draw, 6 s
hold, 4 s fade to black, looping infinitely). Any keyboard or mouse input dismisses it
instantly and resumes the desktop and live wallpaper.

![Sumi-e OLED screensaver timelapse](assets/docs/screensaver-demo.gif)

<sub>Time-lapse preview (8×) · [Watch real-time 80 s 1080p clip (MP4)](assets/sumi-screensaver.mp4)</sub>

Default idle timeline (configured in `bin/sumi-start`):

| Idle time | Action |
|-----------|--------|
| `300 s` (5 min) | Start `sumi-screensaver` (pauses live wallpaper; any input dismisses) |
| `600 s` (10 min) | Stop screensaver and lock via `sumi-lock` (`hyprlock`) |
| `900 s` (15 min) | Turn monitors off (`niri msg action power-off-monitors`) |
| Before sleep | Lock via `sumi-lock` |

Environment variables:

- `SUMI_SCREENSAVER=1|0` (default `1`) — enable or disable the idle screensaver.
- `SUMI_SCREENSAVER_IDLE=<seconds>` (default `300`) — idle delay before starting the screensaver.

### Wallpaper & Accent Tuning

Changing wallpapers triggers a diagonal **wavy ink-wash transition** (`awww` `wave` at
angle `215°` by default; override with `SUMI_TRANSITION=wave|wipe|fade|grow|outer` and
`SUMI_ANGLE=<deg>`).

```sh
SUMI_PREFER=less-saturation wall    # more muted / monochrome accent
SUMI_PREFER=saturation      wall    # vivid accent (default)
SUMI_SCHEME=scheme-neutral  wall    # ultra-neutral palette
```

## Structure

```text
sumi/
├── install.sh                 idempotent installer & symlinker
├── niri/                      config, binds, floating rules & GLSL ink shaders
├── matugen/
│   ├── config.toml            template targets
│   └── templates/             waybar, niri, fuzzel, dunst, btop, wlogout, gtk3/gtk4
├── waybar/                    config.jsonc + style.css
├── lock/                      hyprlock.conf + swaylock fallback
├── sddm/sumi/                 Qt6 QML animated login theme + install-sddm.sh
├── terminal/                  kitty, alacritty, starship, fastfetch & yazi themes
├── firefox/                   OLED userChrome.css + userContent.css
├── wlogout/                   power menu layout & icons
├── assets/                    wallpapers, ink clips, Braille art & README docs
└── bin/                       wall · sumi-wall-live · sumi-start · sumi-lock
                               sumi-screensaver · sumi-mode · sumi-menu · sumi-power
                               sumi-notifyd · sumi-calendar · sumi-utils · sumi-bluetooth
                               sumi-ai · sumi-ai-quota · sumi-ai-popup
```

Generated color files are written at runtime to `~/.cache/sumi/` and each app's config
directory (ignored via `.gitignore`).

## Terminals

Unlike the rest of the desktop, **kitty and alacritty use a fixed palette** (*Cosmic · Sumi* —
pure OLED black, paper-white ink, and crimson/moss accents) stored in `terminal/` and linked
by `install.sh`.

The prompt is [Starship](https://starship.rs) (`terminal/starship.toml`, linked to
~/.config/starship.toml) configured for `fish` with a crimson paintbrush symbol (`󰃣 ❯`).

## Credits

The terminal color palette is adapted from
[**cosmic-sumi-theme**](https://github.com/atraxsrc/cosmic-sumi-theme) by atraxsrc (MIT).

<p align="center">
  <img src="assets/docs/logo-hanko.png" alt="Sumi 墨 seal" width="56">
</p>
