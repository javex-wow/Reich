REICH_CONF="$HOME/.reich.conf"
REICH_NAME="REICH"
REICH_FONT="1"
REICH_LANG="en"

_reich_load() {
    [ -r "$REICH_CONF" ] || return 0
    local key value
    while IFS='=' read -r key value; do
        value="${value%\"}"; value="${value#\"}"
        case "$key" in
            REICH_NAME) REICH_NAME="$value" ;;
            REICH_FONT) REICH_FONT="$value" ;;
            REICH_LANG) REICH_LANG="$value" ;;
        esac
    done < "$REICH_CONF"
    [[ "$REICH_NAME" =~ ^[A-Za-z0-9_-]{1,10}$ ]] || REICH_NAME="REICH"
    case "$REICH_FONT" in 1|2|3) ;; *) REICH_FONT="1" ;; esac
    case "$REICH_LANG" in tr|en|ru) ;; *) REICH_LANG="en" ;; esac
}

_reich_save() {
    local tmp
    tmp="$(mktemp "$HOME/.reich.conf.XXXXXX")" || return 1
    {
        printf 'REICH_NAME="%s"\n' "$REICH_NAME"
        printf 'REICH_FONT="%s"\n' "$REICH_FONT"
        printf 'REICH_LANG="%s"\n' "$REICH_LANG"
    } > "$tmp" && chmod 600 "$tmp" && mv "$tmp" "$REICH_CONF"
}

_t() {
    case "$REICH_LANG:$1" in
        tr:free) echo "boş" ;; ru:free) echo "свободно" ;; *:free) echo "free" ;;
        tr:file) echo "dosya" ;; ru:file) echo "файлов" ;; *:file) echo "file" ;;
        tr:folder) echo "klasör" ;; ru:folder) echo "папок" ;; *:folder) echo "folder" ;;
        tr:name) echo "Banner ismini yazın" ;; ru:name) echo "Введите имя баннера" ;; *:name) echo "Enter banner name" ;;
        tr:choose) echo "Font seçin" ;; ru:choose) echo "Выберите шрифт" ;; *:choose) echo "Choose font" ;;
        tr:bad_name) echo "Geçersiz isim: 1-10 karakter, sadece İngilizce harf, rakam, - ve _" ;;
        ru:bad_name) echo "Недопустимое имя: 1-10 символов, только буквы, цифры, - и _" ;;
        *:bad_name) echo "Invalid name: 1-10 characters, letters, numbers, - and _ only" ;;
        tr:bad_choice) echo "Geçersiz seçim: 1, 2 veya 3 yazın" ;;
        ru:bad_choice) echo "Неверный выбор: введите 1, 2 или 3" ;;
        *:bad_choice) echo "Invalid choice: enter 1, 2 or 3" ;;
        tr:saved) echo "Banner güncellendi" ;; ru:saved) echo "Баннер обновлён" ;; *:saved) echo "Banner updated" ;;
        tr:lang) echo "Dil seçin" ;; ru:lang) echo "Выберите язык" ;; *:lang) echo "Select language" ;;
        tr:lang_saved) echo "Dil: Türkçe" ;; ru:lang_saved) echo "Язык: русский" ;; *:lang_saved) echo "Language: English" ;;
        tr:no_figlet) echo "figlet kurulu değil: pkg install figlet" ;;
        ru:no_figlet) echo "figlet не установлен: pkg install figlet" ;;
        *:no_figlet) echo "figlet is not installed: pkg install figlet" ;;
    esac
}

_reich_month() {
    local i=$((10#$(date +%m) - 1))
    local tr=(Oca Şub Mar Nis May Haz Tem Ağu Eyl Eki Kas Ara)
    local en=(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)
    local ru=(янв фев мар апр мая июн июл авг сен окт ноя дек)
    case "$REICH_LANG" in
        tr) echo "${tr[$i]}" ;; ru) echo "${ru[$i]}" ;; *) echo "${en[$i]}" ;;
    esac
}

_reich_font() {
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

_reich_font_name() {
    case "$1" in
        1) echo "Shadow" ;; 2) echo "Big" ;; 3) echo "Slant" ;;
    esac
}

_reich_ascii() {
    local name="$1" choice="$2" font line i=0 c
    local colors=(255 231 225 219 213 197 196)
    font="$(_reich_font "$choice")"
    while IFS= read -r line; do
        c="${colors[$(( i < 6 ? i : 6 ))]}"
        printf '\e[38;5;%sm%s\e[0m\n' "$c" "$line"
        i=$((i + 1))
    done < <(figlet -f "$font" "$name" 2>/dev/null || figlet "$name")
}

_reich_banner() {
    if ! command -v figlet >/dev/null 2>&1; then
        echo "$REICH_NAME"
        echo "$(_t no_figlet)"
        return 0
    fi
    local -a lines=()
    local line width=0 i=0 c border font
    local colors=(255 231 225 219 213 197 196)
    font="$(_reich_font "$REICH_FONT")"
    mapfile -t lines < <(figlet -f "$font" "$REICH_NAME" 2>/dev/null || figlet "$REICH_NAME")
    for line in "${lines[@]}"; do
        [ "${#line}" -gt "$width" ] && width="${#line}"
    done
    border="$(printf '─%.0s' $(seq 1 $((width + 2))))"
    printf '╭%s╮\n' "$border"
    for line in "${lines[@]}"; do
        c="${colors[$(( i < 6 ? i : 6 ))]}"
        printf '│ \e[38;5;%sm%-*s\e[0m │\n' "$c" "$width" "$line"
        i=$((i + 1))
    done
    printf '│ %-*s │\n' "$width" ""
    printf '╰─[ %s %s ◆ %s ]─[ %s %s ]\n' \
        "$(date +%d)" "$(_reich_month)" "$(date +%H:%M)" \
        "$(df -h "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')" "$(_t free)"
    echo
}

banner() {
    command -v figlet >/dev/null 2>&1 || { echo "$(_t no_figlet)"; return 1; }
    local name choice i
    printf '%s: ' "$(_t name)"
    read -r name || return 1
    name="${name^^}"
    if ! [[ "$name" =~ ^[A-Z0-9_-]{1,10}$ ]]; then
        echo "$(_t bad_name)"
        return 1
    fi
    for i in 1 2 3; do
        echo
        printf '\e[1;36m  [%s] %s\e[0m\n' "$i" "$(_reich_font_name "$i")"
        echo
        _reich_ascii "$name" "$i"
    done
    echo
    printf '%s [1-3]: ' "$(_t choose)"
    read -r choice || return 1
    case "$choice" in
        1|2|3) ;;
        *) echo "$(_t bad_choice)"; return 1 ;;
    esac
    REICH_NAME="$name"
    REICH_FONT="$choice"
    _reich_save || return 1
    echo "$(_t saved)"
    echo
    _reich_banner
}

languages() {
    local choice
    echo
    echo "  $(_t lang)"
    echo
    echo "    1) Türkçe"
    echo
    echo "    2) English"
    echo
    echo "    3) Русский"
    echo
    printf '  [1-3]: '
    read -r choice || return 1
    case "$choice" in
        1) REICH_LANG="tr" ;;
        2) REICH_LANG="en" ;;
        3) REICH_LANG="ru" ;;
        *) echo "$(_t bad_choice)"; return 1 ;;
    esac
    _reich_save || return 1
    echo "  $(_t lang_saved)"
    echo
    _reich_banner
}

_reich_prompt() {
    local files folders
    files="$(find . -maxdepth 1 -type f 2>/dev/null | wc -l)"
    folders="$(find . -maxdepth 1 -mindepth 1 -type d 2>/dev/null | wc -l)"
    PS1="╭──[ \[\e[1;31m\]root@termux\[\e[0m\] ]─[ \[\e[1;34m\]\w\[\e[0m\] ]─[ ${files//[[:space:]]/} $(_t file) · ${folders//[[:space:]]/} $(_t folder) ]\n╰──╼ # "
}
PROMPT_COMMAND="_reich_prompt"

ll() { ls -la --color=auto "$@"; }
refresh() { _reich_load; _reich_banner; }
view() { if [ -f "$1" ]; then nano "$1"; else echo "view: $1"; fi; }
run() { if [ -f "$1" ]; then bash "$1"; else echo "run: $1"; fi; }

help() {
    echo
    echo "  banner      - $(_t name) / font"
    echo
    echo "  languages   - $(_t lang)"
    echo
    echo "  ll          - ls -la"
    echo
    echo "  refresh     - banner"
    echo
    echo "  view <file> - nano"
    echo
    echo "  run <file>  - bash"
    echo
}

_reich_load
_reich_banner