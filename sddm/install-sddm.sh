#!/usr/bin/env bash
# Sumi (墨) — instala el tema SDDM en /usr/share/sddm/themes/sumi y lo activa.
# Ejecutar con: sudo ~/sumi/sddm/install-sddm.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecuta con sudo: sudo $0" >&2
    exit 1
fi

SRC="/home/andres/sumi/sddm/sumi"
DST="/usr/share/sddm/themes/sumi"
CONF_DIR="/etc/sddm.conf.d"
CONF_FILE="$CONF_DIR/10-sumi.conf"

rm -rf "$DST"
cp -r "$SRC" "$DST"
chown -R root:root "$DST"
chmod -R a+rX "$DST"

mkdir -p "$CONF_DIR"
cat > "$CONF_FILE" <<'EOF'
[Theme]
Current=sumi
CursorTheme=capitaine-cursors
EOF

echo "OK: tema SDDM Sumi instalado en $DST y activado en $CONF_FILE"
