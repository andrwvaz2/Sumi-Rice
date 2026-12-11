#!/usr/bin/env bash
# Sumi (墨) — instalador. Idempotente. Enlaza configs y genera la paleta inicial.
set -euo pipefail

SUMI="$HOME/sumi"
CFG="$HOME/.config"
BIN="$HOME/.local/bin"
CACHE="$HOME/.cache/sumi"
TS="$(date +%Y%m%d-%H%M%S)"

say() { printf '\033[1m::\033[0m %s\n' "$*"; }

# backup de un destino si existe y no es ya nuestro symlink
bak() {
    local t="$1"
    [ -e "$t" ] || [ -L "$t" ] || return 0
    if [ -L "$t" ] && [ "$(readlink -f "$t")" = "$(readlink -f "$2" 2>/dev/null)" ]; then return 0; fi
    mv "$t" "$t.pre-sumi-$TS"
    say "backup: $t -> $t.pre-sumi-$TS"
}

link() {  # link <destino> <origen>
    bak "$1" "$2"
    ln -sfn "$2" "$1"
    say "link: $1 -> $2"
}

mkdir -p "$CACHE" "$BIN" \
    "$CFG/fuzzel" "$CFG/dunst" "$CFG/swaylock" "$CFG/wlogout" \
    "$CFG/btop/themes" "$CFG/niri" "$CFG/fastfetch" "$CFG/yazi" \
    "$CFG/gtk-3.0" "$CFG/gtk-4.0" "$CFG/systemd/user" \
    "$HOME/.local/share/dbus-1/services"

# 1) binarios en el PATH
chmod +x "$SUMI"/bin/*
for b in "$SUMI"/bin/*; do
    case "$(basename "$b")" in
        *.bak-*|*.py) continue ;;
    esac
    ln -sfn "$b" "$BIN/$(basename "$b")"
done
say "scripts enlazados en $BIN"

# 2) configs estáticos
link "$CFG/waybar"         "$SUMI/waybar"
link "$CFG/matugen"        "$SUMI/matugen"
link "$CFG/wlogout/layout" "$SUMI/wlogout/layout"

# 2b) terminal (Cosmic·Sumi + OLED + Carmesí)
mkdir -p "$CFG/alacritty" "$CFG/kitty"
link "$CFG/alacritty/colors.toml" "$SUMI/terminal/alacritty.toml"
link "$CFG/kitty/colors.conf"     "$SUMI/terminal/kitty.conf"
link "$CFG/starship.toml"         "$SUMI/terminal/starship.toml"
[ -f "$SUMI/terminal/fastfetch.jsonc" ] && link "$CFG/fastfetch/config.jsonc" "$SUMI/terminal/fastfetch.jsonc"
[ -f "$SUMI/terminal/yazi-theme.toml" ] && link "$CFG/yazi/theme.toml"        "$SUMI/terminal/yazi-theme.toml"

# 2b2) lockscreen sumi-e
mkdir -p "$CFG/swaylock" "$CFG/hypr"
link "$CFG/swaylock/config-paint" "$SUMI/lock/swaylock-paint.conf"
link "$CFG/hypr/hyprlock.conf"    "$SUMI/lock/hyprlock.conf"
link "$CFG/hypr/sumi-reveal.frag" "$SUMI/lock/sumi-reveal.frag"

# 2c) niri (reglas y atajos Sumi)
for kf in config.kdl sumi-rules.kdl sumi-binds.kdl sumi-animations.kdl sumi-spawn.kdl; do
    [ -f "$SUMI/niri/$kf" ] && cp -f "$SUMI/niri/$kf" "$CFG/niri/$kf"
done

# 2d) daemon de notificaciones animado (systemd --user + override D-Bus)
cat > "$CFG/systemd/user/sumi-notifyd.service" <<'EOF'
[Unit]
Description=Sumi (墨) Wayland Notification Daemon
PartOf=graphical-session.target
After=graphical-session.target

[Service]
Type=dbus
BusName=org.freedesktop.Notifications
ExecStart=/home/andres/sumi/bin/sumi-notifyd
ExecReload=/bin/kill -USR1 $MAINPID
Restart=on-failure
RestartSec=1
Slice=session.slice

[Install]
WantedBy=graphical-session.target
EOF

cat > "$HOME/.local/share/dbus-1/services/org.knopwob.dunst.service" <<'EOF'
[D-BUS Service]
Name=org.freedesktop.Notifications
Exec=/home/andres/sumi/bin/sumi-notifyd
SystemdService=sumi-notifyd.service
EOF

systemctl --user daemon-reload 2>/dev/null || true
systemctl --user stop dunst.service 2>/dev/null || true
systemctl --user enable --now sumi-notifyd.service 2>/dev/null || true

# 2e) fish + starship
CF="$CFG/fish/config.fish"
if [ -f "$CF" ] && ! grep -q 'starship init fish' "$CF"; then
    printf '\n# Sumi: prompt Starship\nif status is-interactive\n    starship init fish | source\nend\n' >> "$CF"
    say "fish: starship activado"
fi

# 3) paleta inicial con matugen
FRAME="$CACHE/live-frame.png"
WALL=""
if [ -f "$FRAME" ]; then
    WALL="$FRAME"
elif [ -f "$CACHE/wallpaper" ]; then
    RAW="$(cat "$CACHE/wallpaper")"
    WALL="${RAW#live:}"
fi
[ -n "$WALL" ] && [ -f "$WALL" ] || WALL="$HOME/recreated_sumie_blossom.jpg"

if [ -f "$WALL" ]; then
    say "generando paletas con matugen desde $(basename "$WALL")..."
    matugen image "$WALL" --type "${SUMI_SCHEME:-scheme-tonal-spot}" --mode dark \
        --prefer "${SUMI_PREFER:-saturation}" -c "$SUMI/matugen/config.toml" -q
fi

say "LISTO. Sumi instalado."
echo
echo "   • Barra:         waybar -c ~/.config/waybar/config.jsonc -s ~/.config/waybar/style.css"
echo "   • Wallpaper:     wall -p  |  sumi-wall-live"
echo "   • Bloqueo:       sumi-lock"
echo "   • Screensaver:   sumi-screensaver [start|stop|status] (swayidle a 300s)"
echo "   • Sesión:        sumi-power"
echo "   • Utilidades/IA: sumi-utils  |  sumi-ai  |  sumi-calendar  |  sumi-bluetooth"
echo "   • SDDM (root):   sudo ~/sumi/sddm/install-sddm.sh"
