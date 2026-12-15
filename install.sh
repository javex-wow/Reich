#!/data/data/com.termux/files/usr/bin/bash
# REICH installer

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/bash.bashrc"
TARGET="$PREFIX/etc/bash.bashrc"
CONF="$HOME/.reich.conf"
BACKUP="$HOME/.reich-backup-$(date '+%Y%m%d-%H%M%S')"

echo "╭─[ REICH installer ]"

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX/etc" ]; then
    echo "✗ Run this inside Termux."
    exit 1
fi
if [ ! -f "$SOURCE" ]; then
    echo "✗ bash.bashrc not found next to install.sh"
    exit 1
fi
if ! bash -n "$SOURCE"; then
    echo "✗ bash.bashrc is invalid. Nothing was changed."
    exit 1
fi
echo "✓ bash.bashrc found and valid"

for package in figlet nano; do
    command -v "$package" >/dev/null 2>&1 || pkg install -y "$package"
done
if ! command -v figlet >/dev/null 2>&1; then
    echo "✗ figlet could not be installed."
    exit 1
fi
echo "✓ figlet ready"

font_for() {
    case "$1" in
        1)
            if figlet -f "ANSI Shadow" "A" >/dev/null 2>&1; then
                echo "ANSI Shadow"
            else
                echo "shadow"
            fi
            ;;
        2) echo "big" ;;
        3) echo "slant" ;;
    esac
}

font_label() {
    case "$1" in
        1) echo "Shadow" ;;
        2) echo "Big" ;;
        3) echo "Slant" ;;
    esac
}

preview() {
    local colors=(255 231 225 219 213 197 196)
    local i=0 line
    while IFS= read -r line; do
        printf '\e[38;5;%sm%s\e[0m\n' "${colors[$(( i < 6 ? i : 6 ))]}" "$line"
        i=$((i + 1))
    done < <(figlet -f "$(font_for "$2")" "$1" 2>/dev/null || figlet "$1")
}

while true; do
    printf '╭─[ Banner name (1-10 chars, letters, numbers, - or _) ] '
    read -r NAME < /dev/tty
    NAME="${NAME^^}"
    [[ "$NAME" =~ ^[A-Z0-9_-]{1,10}$ ]] && break
    echo "✗ Invalid name. Please try again."
done

for i in 1 2 3; do
    echo
    printf '\e[1;36m  [%s] %s\e[0m\n' "$i" "$(font_label "$i")"
    echo
    preview "$NAME" "$i"
done

while true; do
    echo
    printf '╭─[ Choose font [1-3] ] '
    read -r FONT < /dev/tty
    case "$FONT" in
        1|2|3) break ;;
        *) echo "✗ Enter 1, 2 or 3." ;;
    esac
done

mkdir -p "$BACKUP"
[ -f "$TARGET" ] && cp "$TARGET" "$BACKUP/bash.bashrc"
[ -f "$CONF" ] && cp "$CONF" "$BACKUP/.reich.conf"
echo "✓ Backup saved: $BACKUP"

if ! cp "$SOURCE" "$TARGET"; then
    echo "✗ Copy failed. Restoring backup."
    [ -f "$BACKUP/bash.bashrc" ] && cp "$BACKUP/bash.bashrc" "$TARGET"
    exit 1
fi
if ! bash -n "$TARGET"; then
    echo "✗ Installed file is invalid. Restoring backup."
    [ -f "$BACKUP/bash.bashrc" ] && cp "$BACKUP/bash.bashrc" "$TARGET"
    exit 1
fi
echo "✓ bash.bashrc installed"

TMP="$(mktemp "$HOME/.reich.conf.XXXXXX")" || exit 1
{
    printf 'REICH_NAME="%s"\n' "$NAME"
    printf 'REICH_FONT="%s"\n' "$FONT"
    printf 'REICH_LANG="%s"\n' "en"
} > "$TMP" && chmod 600 "$TMP" && mv "$TMP" "$CONF"
echo "✓ Settings saved. Language: English"

echo "╰─[ Done. Restart Termux. Commands: banner, languages, help ]"