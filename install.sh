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
    "$CFG/btop/themes" "$CFG/niri"

# 1) binarios en el PATH
chmod +x "$SUMI"/bin/*
for b in "$SUMI"/bin/*; do
    ln -sfn "$b" "$BIN/$(basename "$b")"
done
say "scripts enlazados en $BIN (wall, sumi-start, sumi-lock)"

# 2) configs estáticos
link "$CFG/waybar"        "$SUMI/waybar"
link "$CFG/matugen"       "$SUMI/matugen"
link "$CFG/wlogout/layout" "$SUMI/wlogout/layout"

# 2b) paleta FIJA de terminal (Cosmic·Sumi), desacoplada de matugen
mkdir -p "$CFG/alacritty" "$CFG/kitty"
link "$CFG/alacritty/colors.toml" "$SUMI/terminal/alacritty.toml"
link "$CFG/kitty/colors.conf"     "$SUMI/terminal/kitty.conf"

# 2b2) lock de pintura sumi-e
mkdir -p "$CFG/swaylock" "$CFG/hypr"
link "$CFG/swaylock/config-paint"  "$SUMI/lock/swaylock-paint.conf"   # fallback
link "$CFG/hypr/hyprlock.conf"     "$SUMI/lock/hyprlock.conf"         # preferido
link "$CFG/hypr/sumi-reveal.frag"  "$SUMI/lock/sumi-reveal.frag"

# 2c) prompt Starship Sumi + activación en fish
link "$CFG/starship.toml" "$SUMI/terminal/starship.toml"
CF="$CFG/fish/config.fish"
if [ -f "$CF" ] && ! grep -q 'starship init fish' "$CF"; then
    printf '\n# Sumi: prompt Starship\nif status is-interactive\n    starship init fish | source\nend\n' >> "$CF"
    say "fish: starship activado"
fi

# 3) paleta inicial: usa wallpaper guardado, o el de clavis, o el por defecto
WALL=""
[ -f "$CACHE/wallpaper" ] && WALL="$(cat "$CACHE/wallpaper")"
if [ -z "$WALL" ] || [ ! -f "$WALL" ]; then
    WALL="$(jq -r '.wallpaper.path // empty' "$CFG/clavis/config.json" 2>/dev/null || true)"
fi
[ -n "$WALL" ] && [ -f "$WALL" ] || WALL="$HOME/Pictures/wallpapers/k81776.jpg"
echo "$WALL" > "$CACHE/wallpaper"
say "wallpaper semilla: $WALL"

say "generando paletas con matugen..."
matugen image "$WALL" --type "${SUMI_SCHEME:-scheme-tonal-spot}" --mode dark \
    --prefer "${SUMI_PREFER:-saturation}" -c "$SUMI/matugen/config.toml" -q

say "LISTO. Sumi instalado."
echo
echo "   • Barra:        waybar -c ~/.config/waybar/config.jsonc -s ~/.config/waybar/style.css"
echo "   • Cambiar wall: wall -p    (selector)   |   wall /ruta/img"
echo "   • Bloqueo:      sumi-lock"
echo "   • Arranque:     ~/sumi/bin/sumi-start  (engánchalo en niri spawn-at-startup)"
