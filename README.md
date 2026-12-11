<p align="center">
  <img src="assets/docs/banner.png" alt="Sumi (墨) — niri · wayland · dark minimal" width="100%">
</p>

# Sumi (墨)

Custom Wayland rice for **niri** — *OLED black + crimson / sumi-e minimal* aesthetic:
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

## Ink Animations (Sumi-e)

### Window Open / Close Shader (`niri`)

Windows open and close by **dissolving like wet ink on paper** (custom GLSL noise-reveal
shader in `niri/sumi-animations.kdl`) with fluid bezier motion curves.

![Sumi-e ink window animation in niri](assets/docs/ink-animation.gif)

<sub>[Watch full 1080p 60fps clip (MP4)](assets/docs/ink-animation.mp4)</sub>

### Lockscreen Ink-Drawing Intro (`sumi-lock`)

Triggering `sumi-lock` plays a full-screen sumi-e brushstroke intro (`mpvpaper` overlay)
that paints the sakura branch onto rice paper before handing off seamlessly to `hyprlock`.

![Sumi-e lockscreen ink-drawing animation](assets/docs/lock-animation.gif)

<sub>[Watch full 1080p 60fps clip (MP4)](assets/docs/lock-animation.mp4)</sub>

## Stack

| Component      | Tool |
|----------------|------|
| Compositor     | `niri` (Wayland) |
| Bar            | `waybar` (with AI quota monitor, calendar & utility popups) |
| Launcher / Menus | `sumi-menu` (animated OLED + Sumi monochrome icons) / `fuzzel` |
| Notifications  | `sumi-notifyd` (custom) / `dunst` |
| Wallpaper      | `awww` (`swww`) + `mpvpaper` (live ink wallpaper & lock intro) |
| Lockscreen     | `hyprlock` (fallback: `swaylock-effects`) |
| Display Manager| `SDDM` (custom Qt6 QML theme `sddm/sumi`) |
| Power Menu     | `sumi-power` / `wlogout` |
| Color Engine   | `matugen` |
| Terminals      | `kitty`, `alacritty`, `starship` (`fish`) |
| System Monitor | `btop`, `fastfetch`, `yazi` |
| Browser / Apps | `Firefox` (`userChrome.css`), `GTK 3/4` (`Nautilus`) |

## Installation

```sh
git clone https://github.com/andrwvaz2/Sumi-Rice.git ~/sumi
~/sumi/install.sh
```

Hook the startup script in `~/.config/niri/config.kdl`:

```kdl
spawn-sh-at-startup "~/sumi/bin/sumi-start"
```

and include the generated layout & ink animations:

```kdl
include "sumi-layout.kdl"
include "sumi-animations.kdl"
```

## Usage

```sh
wall -p            # pick a wallpaper (fuzzel) and re-theme the whole desktop
wall /path/to/img  # apply a specific wallpaper
wall               # re-apply the last wallpaper

sumi-lock          # play sumi-e intro and lock screen (hyprlock)
sumi-screensaver   # start/stop slow sumi-e ink screensaver manually
sumi-mode          # toggle OLED dark / rice-paper light mode (Mod+Shift+T)
sumi-power         # OLED power menu
```

### Screensaver (`sumi-screensaver`)

When the session sits idle, `swayidle` launches `sumi-screensaver` — a slow, meditative
sumi-e ink painting drawing itself on pure `#000000` (`mpvpaper` overlay, ~68 s draw, 6 s
hold, 4.5 s fade to black, looping infinitely). Any keyboard or mouse input dismisses it
instantly and resumes the desktop and live wallpaper.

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

Changing wallpapers triggers an expanding **ink-drop transition** (`awww` `grow` by default;
override with `SUMI_TRANSITION=grow|outer|wave|fade`).

```sh
SUMI_PREFER=less-saturation wall    # more muted / monochrome accent
SUMI_PREFER=saturation      wall    # vivid accent (default)
SUMI_SCHEME=scheme-neutral  wall    # ultra-neutral palette
```

## Structure

```text
sumi/
├── install.sh                 idempotent installer & symlinker
├── niri/                      sumi-animations.kdl (GLSL ink shaders)
├── matugen/
│   ├── config.toml            template targets
│   └── templates/             color templates (single source of truth)
├── waybar/                    config.jsonc + style.css
├── lock/                      hyprlock.conf + swaylock fallback
├── sddm/sumi/                 Qt6 QML animated login theme
├── terminal/                  kitty, alacritty, starship, yazi themes
├── firefox/                   userChrome.css OLED theme
├── wlogout/                   power menu layout & icons
├── assets/                    wallpapers, ink intro clips & README docs
└── bin/                       wall · sumi-start · sumi-lock · sumi-screensaver
                               sumi-menu · sumi-mode · sumi-notifyd · sumi-power
                               sumi-calendar · sumi-ai-quota
```

Generated color files are written at runtime to `~/.cache/sumi/` and each app's config
directory (ignored via `.gitignore`).

## Terminals

Unlike the rest of the desktop, **kitty and alacritty use a fixed palette** (*Cosmic · Sumi* —
pure OLED black, paper-white ink, and crimson/moss accents) stored in `terminal/` and linked
by `install.sh`.

The prompt is [Starship](https://starship.rs) (`terminal/starship.toml`, linked to
`~/.config/starship.toml`) configured for `fish`.

## Credits

The terminal color palette is adapted from
[**cosmic-sumi-theme**](https://github.com/atraxsrc/cosmic-sumi-theme) by atraxsrc (MIT).

<p align="center">
  <img src="assets/docs/logo-hanko.png" alt="Sumi 墨 seal" width="56">
</p>
