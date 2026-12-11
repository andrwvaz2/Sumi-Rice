#!/usr/bin/env bash
# Sumi (墨) — uninstaller. Mirrors install.sh safely: removes only Sumi symlinks/files,
# restores .pre-sumi-* backups, moves unbacked Sumi configs aside, and never runs sudo.
set -euo pipefail

SUMI="${SUMI:-$HOME/sumi}"
CFG="$HOME/.config"
BIN="$HOME/.local/bin"
CACHE="$HOME/.cache/sumi"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$CFG/sumi-backup-$TS"

DRY_RUN=0
ASSUME_YES=0

REMOVED=()
RESTORED=()
MOVED=()

usage() {
    cat <<'EOF'
Usage: uninstall.sh [OPTIONS]

Safely remove Sumi (墨) symlinks, generated configs, and user services created by install.sh.
Pre-existing *.pre-sumi-* backups are restored; Sumi configs without a pre-sumi backup are
moved to ~/.config/sumi-backup-<timestamp>/ rather than deleted.

Options:
  -n, --dry-run   Print what would be done without modifying any files or services
  -y, --yes       Skip interactive confirmation prompt
  -h, --help      Show this help message
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=1 ;;
        -y|--yes)     ASSUME_YES=1 ;;
        -h|--help)    usage; exit 0 ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

say() { printf '\033[1m::\033[0m %s\n' "$*"; }

if [ "$DRY_RUN" -eq 1 ]; then
    say "DRY RUN — no files or services will be modified."
elif [ "$ASSUME_YES" -eq 0 ]; then
    printf 'Uninstall Sumi symlinks, generated configs, and user service from %s? [y/N] ' "$HOME"
    read -r ans
    case "$ans" in
        y|Y|yes|YES) ;;
        *) echo "Aborted."; exit 0 ;;
    esac
fi

sumi_real="$(readlink -f "$SUMI" 2>/dev/null || printf '%s' "$SUMI")"

is_sumi_symlink() {
    local target="$1"
    [ -L "$target" ] || return 1
    local dest
    dest="$(readlink -f "$target" 2>/dev/null || readlink "$target" 2>/dev/null || true)"
    case "$dest" in
        "$sumi_real"/*|"$SUMI"/*) return 0 ;;
        *) return 1 ;;
    esac
}

move_aside() {
    local path="$1"
    [ -e "$path" ] || [ -L "$path" ] || return 0
    local rel="${path#"$CFG/"}"
    local dst="$BACKUP_DIR/$rel"
    if [ "$DRY_RUN" -eq 1 ]; then
        say "[dry-run] move aside: $path -> $dst"
    else
        mkdir -p "$(dirname "$dst")"
        mv "$path" "$dst"
        say "moved aside: $path -> $dst"
    fi
    MOVED+=("$path -> $dst")
}

unlink_and_restore() {
    local target="$1"
    if is_sumi_symlink "$target"; then
        if [ "$DRY_RUN" -eq 1 ]; then
            say "[dry-run] remove symlink: $target"
        else
            rm -f "$target"
            say "removed symlink: $target"
        fi
        REMOVED+=("$target")

        # Restore newest pre-sumi backup if one exists
        local latest=""
        local cand
        for cand in "${target}.pre-sumi-"*; do
            [ -e "$cand" ] || [ -L "$cand" ] || continue
            latest="$cand"
        done
        if [ -n "$latest" ]; then
            if [ "$DRY_RUN" -eq 1 ]; then
                say "[dry-run] restore backup: $latest -> $target"
            else
                mv "$latest" "$target"
                say "restored backup: $latest -> $target"
            fi
            RESTORED+=("$target (from $(basename "$latest"))")
        fi
    fi
}

# 1) Remove Sumi symlinks in ~/.local/bin
if [ -d "$BIN" ]; then
    for link_path in "$BIN"/*; do
        [ -L "$link_path" ] || continue
        if is_sumi_symlink "$link_path"; then
            if [ "$DRY_RUN" -eq 1 ]; then
                say "[dry-run] remove bin symlink: $link_path"
            else
                rm -f "$link_path"
                say "removed bin symlink: $link_path"
            fi
            REMOVED+=("$link_path")
        fi
    done
fi

# 2) Remove Sumi config symlinks & restore .pre-sumi-* backups
LINKED_TARGETS=(
    "$CFG/waybar"
    "$CFG/matugen"
    "$CFG/wlogout/layout"
    "$CFG/alacritty/colors.toml"
    "$CFG/kitty/colors.conf"
    "$CFG/starship.toml"
    "$CFG/fastfetch/config.jsonc"
    "$CFG/yazi/theme.toml"
    "$CFG/swaylock/config-paint"
    "$CFG/hypr/hyprlock.conf"
    "$CFG/hypr/sumi-reveal.frag"
)
for t in "${LINKED_TARGETS[@]}"; do
    unlink_and_restore "$t"
done

# 3) Move aside copied niri configs (only if Sumi-authored)
for kf in config.kdl sumi-rules.kdl sumi-binds.kdl sumi-animations.kdl sumi-spawn.kdl; do
    f="$CFG/niri/$kf"
    if [ -f "$f" ] && { [[ "$kf" == sumi-* ]] || grep -q 'Sumi (墨)' "$f" 2>/dev/null; }; then
        move_aside "$f"
    fi
done

# 4) Move aside matugen-generated configs (only if Sumi-generated)
GENERATED_TARGETS=(
    "$CFG/fuzzel/fuzzel.ini"
    "$CFG/dunst/dunstrc"
    "$CFG/swaylock/config"
    "$CFG/wlogout/style.css"
    "$CFG/btop/themes/sumi.theme"
    "$CFG/niri/sumi-layout.kdl"
    "$CFG/gtk-3.0/gtk.css"
    "$CFG/gtk-4.0/gtk.css"
)
for gf in "${GENERATED_TARGETS[@]}"; do
    if [ -f "$gf" ] && grep -q 'Sumi (墨)' "$gf" 2>/dev/null; then
        move_aside "$gf"
    fi
done

# 5) Stop/disable sumi-notifyd user service and remove D-Bus override
SVC_FILE="$CFG/systemd/user/sumi-notifyd.service"
DBUS_FILE="$HOME/.local/share/dbus-1/services/org.knopwob.dunst.service"

if [ -f "$SVC_FILE" ] && grep -q 'sumi-notifyd' "$SVC_FILE" 2>/dev/null; then
    if [ "$DRY_RUN" -eq 1 ]; then
        say "[dry-run] systemctl --user disable --now sumi-notifyd.service"
        say "[dry-run] remove: $SVC_FILE"
    else
        systemctl --user disable --now sumi-notifyd.service >/dev/null 2>&1 || true
        rm -f "$SVC_FILE"
        say "disabled & removed: $SVC_FILE"
    fi
    REMOVED+=("$SVC_FILE")
fi

if [ -f "$DBUS_FILE" ] && grep -q 'sumi-notifyd' "$DBUS_FILE" 2>/dev/null; then
    if [ "$DRY_RUN" -eq 1 ]; then
        say "[dry-run] remove: $DBUS_FILE"
    else
        rm -f "$DBUS_FILE"
        say "removed: $DBUS_FILE"
    fi
    REMOVED+=("$DBUS_FILE")
fi

if [ "$DRY_RUN" -eq 0 ]; then
    systemctl --user daemon-reload >/dev/null 2>&1 || true
fi

# 6) Remove Sumi starship snippet from fish/config.fish (if added by install.sh)
CF="$CFG/fish/config.fish"
if [ -f "$CF" ] && grep -q '^# Sumi: prompt Starship' "$CF" 2>/dev/null; then
    if [ "$DRY_RUN" -eq 1 ]; then
        say "[dry-run] strip '# Sumi: prompt Starship' block from $CF (backup to $BACKUP_DIR/fish/config.fish)"
    else
        mkdir -p "$BACKUP_DIR/fish"
        cp -p "$CF" "$BACKUP_DIR/fish/config.fish"
        python3 -c '
p = "'"$CF"'"
with open(p, "r", encoding="utf-8") as f:
    txt = f.read()
block = "\n# Sumi: prompt Starship\nif status is-interactive\n    starship init fish | source\nend\n"
txt = txt.replace(block, "\n").rstrip() + "\n"
with open(p, "w", encoding="utf-8") as f:
    f.write(txt)
'
        say "stripped Sumi starship block from $CF (backup saved)"
    fi
    MOVED+=("$CF (backup) -> $BACKUP_DIR/fish/config.fish")
fi

# 7) Remove Sumi runtime cache (~/.cache/sumi)
if [ -d "$CACHE" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
        say "[dry-run] remove cache dir: $CACHE"
    else
        rm -rf "$CACHE"
        say "removed cache dir: $CACHE"
    fi
    REMOVED+=("$CACHE")
fi

# ── Summary ──
echo
say "Summary ($([ "$DRY_RUN" -eq 1 ] && echo 'dry-run' || echo 'completed')):"
echo "  Removed:  ${#REMOVED[@]} item(s)"
echo "  Restored: ${#RESTORED[@]} item(s)"
echo "  Moved:    ${#MOVED[@]} item(s)"
if [ "${#MOVED[@]}" -gt 0 ]; then
    echo "  Backup:   $BACKUP_DIR"
fi
echo
echo "Left for manual removal (not touched automatically):"
echo "  • SDDM theme (requires sudo):"
echo "      sudo rm -rf /usr/share/sddm/themes/sumi /etc/sddm.conf.d/10-sumi.conf"
echo "  • Custom folder icons (optional):"
echo "      rm -rf ~/.local/share/icons/Sumi-Folders && gsettings set org.gnome.desktop.interface icon-theme 'Adwaita'"
echo "  • Your personal calendar notes (preserved): ~/.local/share/sumi/calendar-notes.json"
echo "  • This repository: $SUMI"
