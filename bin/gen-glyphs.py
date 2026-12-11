#!/usr/bin/env python3
# Sumi (墨) — genera los configs que llevan glifos Nerd Font, por punto de código
# (escribir los glifos a mano los pierde en algunos editores). Idempotente.
import json
import os

HOME = os.path.expanduser("~")
SUMI = os.path.join(HOME, "sumi")

# ── glifos (codepoints Nerd Font) ──
g = lambda cp: chr(cp)
WIFI       = g(0xF1EB)   #
ETHERNET   = g(0xF06E3)  # 󰛣
WIFI_OFF   = g(0xF05AA)  # 󰖪
VOL_MUTE   = g(0xF075F)  # 󰝟
VOL_LOW    = g(0xF027)   #
VOL_MED    = g(0xF027)   #
VOL_HIGH   = g(0xF028)   #
HEADPHONE  = g(0xF025)   #
BAT        = [g(0xF244), g(0xF243), g(0xF242), g(0xF241), g(0xF240)]
BOLT       = g(0xF0E7)   #
PLUG       = g(0xF1E6)   #
POWER      = g(0xF011)   #
CPU_ICON   = g(0xF035B)  # 󰍛
MEM_ICON   = g(0xEFC5)   # 
BT_ON      = g(0xF00AF)  # 󰂯
BT_OFF     = g(0xF00B2)  # 󰂲
BT_CONN    = g(0xF00B1)  # 󰂱
MUSIC_ICON = g(0xF001)   #
PAUSE_ICON = g(0xF03E4)  # 󰏤
BRIGHT_ICONS = [g(0xF00DE), g(0xF00DF), g(0xF00E0)]  # 󰃞 󰃟 󰃠
CAFE_ON    = g(0xF0176)  # 󰅶
CAFE_OFF   = g(0xF0FAA)  # 󰾪
AI_ICON    = g(0xF06A9)  # 󰚩
WS_ACTIVE  = g(0xF192)   #  punto anillado (activo)
WS_DEFAULT = g(0xF111)   # ● ocupado
WS_EMPTY   = g(0xF10C)   # ○ vacío

config = {
    "layer": "top",
    "position": "top",
    "height": 42,
    "spacing": 8,
    "margin-top": 2,
    "margin-left": 12,
    "margin-right": 12,
    "modules-left": ["custom/utils", "niri/workspaces", "custom/mode", "niri/window", "mpris"],
    "modules-center": ["clock", "custom/ai-quota"],
    "modules-right": [
        "tray",
        "cpu",
        "memory",
        "backlight",
        "idle_inhibitor",
        "bluetooth",
        "network",
        "pulseaudio",
        "battery",
        "custom/ai",
        "custom/power",
    ],
    "custom/utils": {
        "format": "墨",
        "tooltip": True,
        "tooltip-format": "Utilidades Sumi (clic) · Wallpaper (clic derecho)",
        "on-click": "/home/andres/sumi/bin/sumi-utils",
        "on-click-right": "/home/andres/sumi/bin/wall -p",
    },
    "custom/mode": {
        "exec": "/home/andres/sumi/bin/sumi-mode waybar",
        "return-type": "json",
        "signal": 9,
        "interval": "once",
        "on-click": "/home/andres/sumi/bin/sumi-mode toggle",
    },
    "niri/workspaces": {
        "format": "{icon}",
        "format-icons": {
            "active": WS_ACTIVE,
            "default": WS_DEFAULT,
            "empty": WS_EMPTY,
        },
    },
    "niri/window": {
        "format": "{app_id}",
        "max-length": 32,
        "separate-outputs": True,
        "icon": False,
        "tooltip": False,
        "rewrite": {
            "org\\.mozilla\\.firefox": "firefox",
            "com\\.mitchellh\\.ghostty": "ghostty",
            ".*\\.([^.]+)$": "$1",
        },
    },
    "clock": {
        "interval": 10,
        "format": "{:%H:%M}",
        "format-alt": "{:%a %d %b · %H:%M}",
        "tooltip": False,
        "on-click": "/home/andres/sumi/bin/sumi-calendar",
        "on-click-right": "mode",
    },
    "custom/ai-quota": {
        "exec": "/home/andres/sumi/bin/sumi-ai-quota",
        "return-type": "json",
        "interval": 120,
        "signal": 8,
        "tooltip": False,
        "on-click": "/home/andres/sumi/bin/sumi-ai-popup",
        "on-click-right": "bash -lc '/home/andres/sumi/bin/sumi-ai-quota --refresh >/dev/null && pkill -RTMIN+8 waybar && notify-send -a \"Sumi IA\" \"Cuotas actualizadas\"'",
    },
    "mpris": {
        "format": f"{MUSIC_ICON}  {{title}}",
        "format-paused": f"{PAUSE_ICON}  {{title}}",
        "format-stopped": "",
        "max-length": 28,
        "tooltip-format": "{player} · {artist} — {title}\nClic: play/pausa · Clic der.: siguiente · Rueda: cambiar",
        "on-click": "playerctl play-pause",
        "on-click-right": "playerctl next",
        "on-click-middle": "playerctl previous",
        "on-scroll-up": "playerctl next",
        "on-scroll-down": "playerctl previous",
    },
    "cpu": {
        "interval": 5,
        "format": f"{CPU_ICON} {{usage}}%",
        "states": {"warning": 70, "critical": 90},
        "tooltip": True,
        "on-click": "kitty --app-id=sumi-float --title 'Sumi · btop' -e btop",
    },
    "memory": {
        "interval": 10,
        "format": f"{MEM_ICON} {{percentage}}%",
        "states": {"warning": 75, "critical": 90},
        "tooltip-format": "{used:0.1f} GiB / {total:0.1f} GiB",
        "on-click": "kitty --app-id=sumi-float --title 'Sumi · btop' -e btop",
    },
    "backlight": {
        "device": "intel_backlight",
        "format": "{icon} {percent}%",
        "format-icons": BRIGHT_ICONS,
        "scroll-step": 5,
        "tooltip-format": "Brillo: {percent}%",
    },
    "idle_inhibitor": {
        "format": "{icon}",
        "format-icons": {
            "activated": CAFE_ON,
            "deactivated": CAFE_OFF,
        },
        "tooltip-format-activated": "Cafeína activa (bloqueo pausado)",
        "tooltip-format-deactivated": "Reposo normal",
    },
    "bluetooth": {
        "format": BT_ON,
        "format-disabled": BT_OFF,
        "format-off": BT_OFF,
        "format-connected": f"{BT_CONN} {{device_alias}}",
        "format-connected-battery": f"{BT_CONN} {{device_alias}} {{device_battery_percentage}}%",
        "tooltip-format": "{controller_alias} · {num_connections} conectados",
        "tooltip-format-connected": "{controller_alias} · {num_connections} conectados\n\n{device_enumerate}",
        "tooltip-format-enumerate-connected": "{device_alias} ({device_address})",
        "tooltip-format-enumerate-connected-battery": "{device_alias} · {device_battery_percentage}%",
        "on-click": "/home/andres/sumi/bin/sumi-bluetooth",
        "on-click-right": "bluetoothctl power $(bluetoothctl show | grep -q 'Powered: yes' && echo off || echo on)",
    },
    "network": {
        "format-wifi": WIFI,
        "format-ethernet": ETHERNET,
        "format-linked": ETHERNET,
        "format-disconnected": WIFI_OFF,
        "tooltip-format-wifi": "{essid} · {signalStrength}% · {ipaddr}",
        "tooltip-format-ethernet": "{ifname} · {ipaddr}",
        "tooltip-format-disconnected": "Sin conexión",
        "on-click": "kitty --app-id=sumi-float --title nmtui -e nmtui",
    },
    "pulseaudio": {
        "format": "{icon} {volume}%",
        "format-muted": f"{VOL_MUTE} muted",
        "format-icons": {
            "headphone": HEADPHONE,
            "default": [VOL_LOW, VOL_MED, VOL_HIGH],
        },
        "scroll-step": 5,
        "on-click": "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
        "on-click-right": "pwvucontrol",
    },
    "battery": {
        "interval": 30,
        "states": {"good": 80, "warning": 30, "critical": 15},
        "format": "{icon} {capacity}%",
        "format-charging": f"{BOLT} {{capacity}}%",
        "format-plugged": f"{PLUG} {{capacity}}%",
        "format-icons": BAT,
        "tooltip-format": "{timeTo} · {power}W",
    },
    "tray": {
        "icon-size": 16,
        "spacing": 10,
    },
    "custom/ai": {
        "format": AI_ICON,
        "tooltip": True,
        "tooltip-format": "IA Sumi (clic: menú · clic derecho: agy)",
        "on-click": "/home/andres/sumi/bin/sumi-ai",
        "on-click-right": "kitty --app-id=sumi-float --title 'Sumi · agy' -e agy",
    },
    "custom/power": {
        "format": POWER,
        "tooltip": False,
        "on-click": "/home/andres/sumi/bin/sumi-power",
    },
}

with open(os.path.join(SUMI, "waybar", "config.jsonc"), "w", encoding="utf-8") as f:
    f.write("// Sumi (墨) — waybar. Generado por bin/gen-glyphs.py (glifos Nerd Font).\n")
    json.dump(config, f, ensure_ascii=False, indent=4)
    f.write("\n")

# ── wlogout layout ──
LOCK   = g(0xF023)
LOGOUT = g(0xF0343)
SLEEP  = g(0xF0904)
HIBER  = g(0xF0717)
REBOOT = g(0xF0709)
SHUT   = g(0xF0425)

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
