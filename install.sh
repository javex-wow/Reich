#!/data/data/com.termux/files/usr/bin/bash
# REICH installer
set -u
touch "$HOME/.hushlogin"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/bash.bashrc"
TARGET="$PREFIX/etc/bash.bashrc"
CONF="$HOME/.reich.conf"

echo; echo "  REICH installation"; echo "  ------------------"; echo

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX/etc" ]; then
    echo "  This installer is for Termux."; exit 1
fi
if [ ! -f "$SOURCE" ]; then
    echo "  bash.bashrc not found next to install.sh."; exit 1
fi
if ! bash -n "$SOURCE" 2>/dev/null; then
    echo "  bash.bashrc has a syntax error. Nothing was changed."; exit 1
fi

for package in figlet nano; do
    command -v "$package" >/dev/null 2>&1 || {
        echo "  Installing $package..."
        pkg install -y "$package" >/dev/null 2>&1
    }
done

if [ -f "$TARGET" ] && ! cmp -s "$SOURCE" "$TARGET"; then
    BACKUP="$HOME/.reich-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP"
    cp "$TARGET" "$BACKUP/bash.bashrc"
    [ -f "$CONF" ] && cp "$CONF" "$BACKUP/.reich.conf"
    echo "  Backup saved: $BACKUP"
fi

cp "$SOURCE" "$TARGET"

mkdir -p "$HOME/.termux"
COLORS="$HOME/.termux/colors.properties"
touch "$COLORS"
if grep -q '^cursor=' "$COLORS"; then
    sed -i 's/^cursor=.*/cursor=#0000CD/' "$COLORS"
else
    echo 'cursor=#0000CD' >> "$COLORS"
fi

PROPS="$HOME/.termux/termux.properties"
touch "$PROPS"
if ! grep -q '^extra-keys' "$PROPS"; then
    printf "extra-keys = [['ESC','TAB','CTRL','ALT','-','/','~']]\n" >> "$PROPS"
fi

command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings

while true; do
    printf '  Banner name (3-9 characters, English letters and numbers): '
    read -r NAME < /dev/tty
    NAME="${NAME^^}"
    [[ "$NAME" =~ ^[A-Z0-9]{3,9}$ ]] && break
    echo "  Invalid name. Try again."
done

TMP="$(mktemp "$HOME/.reich.conf.XXXXXX")"
{
    printf 'REICH_NAME=%q\n' "$NAME"
    printf 'REICH_FONT=%q\n' "1"
    printf 'REICH_LANG=%q\n' "en"
} > "$TMP"
chmod 600 "$TMP"
mv "$TMP" "$CONF"

echo
echo "  Installed. Default language: English."
echo "  Restart Termux, then use: banner, languages, help"
echo