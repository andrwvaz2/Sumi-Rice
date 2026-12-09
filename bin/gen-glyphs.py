#!/usr/bin/env python3
# Sumi (墨) — genera los configs que llevan glifos Nerd Font, por punto de código
# (escribir los glifos a mano los pierde en algunos editores). Idempotente.
import json, os

HOME = os.path.expanduser("~")
SUMI = os.path.join(HOME, "sumi")

# ── glifos (codepoints Nerd Font) ──
g = lambda cp: chr(cp)
WIFI       = g(0xF1EB)   #
ETHERNET   = g(0xF06E3)  # ethernet
WIFI_OFF   = g(0xF05AA)  # 󰖪
VOL_MUTE   = g(0xF075F)  # 󰝟
VOL_LOW    = g(0xF027)   #
VOL_MED    = g(0xF027)   #
VOL_HIGH   = g(0xF028)   #
HEADPHONE  = g(0xF025)   #
BAT = [g(0xF244), g(0xF243), g(0xF242), g(0xF241), g(0xF240)]  # empty..full
BOLT       = g(0xF0E7)   #
PLUG       = g(0xF1E6)   #
POWER      = g(0xF011)   #
WS_ACTIVE  = g(0xF111)   # ● filled
WS_DEFAULT = g(0xF111)   # ● filled (color lo diferencia)
WS_EMPTY   = g(0xF10C)   # ○ hollow

config = {
    "layer": "top", "position": "top", "height": 30, "spacing": 0,
    "margin-top": 6, "margin-left": 10, "margin-right": 10,
    "modules-left": ["niri/workspaces", "niri/window"],
    "modules-center": ["clock"],
    "modules-right": ["tray", "network", "pulseaudio", "battery", "custom/power"],

    "niri/workspaces": {
        "format": "{icon}",
        "format-icons": {"active": WS_ACTIVE, "default": WS_DEFAULT, "empty": WS_EMPTY},
    },
    "niri/window": {
        "format": "{title}", "max-length": 48, "separate-outputs": True,
        "icon": False, "tooltip": False,
    },
    "clock": {
        "interval": 10, "format": "{:%H:%M}", "format-alt": "{:%a %d %b}",
        "tooltip-format": "<tt>{calendar}</tt>",
        "calendar": {"mode": "month", "format": {"today": "<b>{}</b>"}},
    },
    "network": {
        "format-wifi": WIFI, "format-ethernet": ETHERNET, "format-linked": ETHERNET,
        "format-disconnected": WIFI_OFF,
        "tooltip-format-wifi": "{essid}  ·  {signalStrength}%  ·  {ipaddr}",
        "tooltip-format-ethernet": "{ipaddr}",
        "tooltip-format-disconnected": "Sin conexión",
        "on-click": "alacritty -e nmtui",
    },
    "pulseaudio": {
        "format": "{icon} {volume}%", "format-muted": VOL_MUTE + " muted",
        "format-icons": {"headphone": HEADPHONE, "default": [VOL_LOW, VOL_MED, VOL_HIGH]},
        "scroll-step": 5,
        "on-click": "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
        "on-click-right": "pavucontrol",
    },
    "battery": {
        "interval": 30, "states": {"good": 80, "warning": 30, "critical": 15},
        "format": "{icon} {capacity}%", "format-charging": BOLT + " {capacity}%",
        "format-plugged": PLUG + " {capacity}%", "format-icons": BAT,
        "tooltip-format": "{timeTo}  ·  {power}W",
    },
    "tray": {"icon-size": 14, "spacing": 10},
    "custom/power": {
        "format": POWER, "tooltip": False,
        "on-click": "wlogout -b 6 -p layer-shell",
    },
}

with open(os.path.join(SUMI, "waybar", "config.jsonc"), "w", encoding="utf-8") as f:
    f.write("// Sumi (墨) — waybar. Generado por bin/gen-glyphs.py (glifos Nerd Font).\n")
    json.dump(config, f, ensure_ascii=False, indent=4)
    f.write("\n")

# ── wlogout layout ──
LOCK   = g(0xF023)   #
LOGOUT = g(0xF0343)  # 󰍃
SLEEP  = g(0xF0904)  # 󰤄 (moon-ish)  -> usa weather-night
HIBER  = g(0xF0717)  # snowflake
REBOOT = g(0xF0709)  # 󰜉 restart
SHUT   = g(0xF0425)  # 󰐥 power

entries = [
    ("lock", "swaylock", LOCK, "l"),
    ("logout", "niri msg action quit --skip-confirmation", LOGOUT, "e"),
    ("suspend", "systemctl suspend", SLEEP, "u"),
    ("hibernate", "systemctl hibernate", HIBER, "h"),
    ("reboot", "systemctl reboot", REBOOT, "r"),
    ("shutdown", "systemctl poweroff", SHUT, "s"),
]
with open(os.path.join(SUMI, "wlogout", "layout"), "w", encoding="utf-8") as f:
    for label, action, text, key in entries:
        obj = {"label": label, "action": action, "text": text, "keybind": key}
        f.write(json.dumps(obj, ensure_ascii=False) + "\n")

print("OK: config.jsonc y wlogout/layout regenerados con glifos.")
