# REICH

REICH_CONF="$HOME/.reich.conf"
REICH_NAME="REICH"
REICH_FONT="1"
REICH_LANG="en"

_reich_load() {
    [ -f "$REICH_CONF" ] || return 0
    local key value
    while IFS='=' read -r key value; do
        value="${value%\"}"; value="${value#\"}"
        case "$key" in
            REICH_NAME) REICH_NAME="$value" ;;
            REICH_FONT) REICH_FONT="$value" ;;
            REICH_LANG) REICH_LANG="$value" ;;
        esac
    done < "$REICH_CONF"
}

_reich_save() {
    local tmp
    tmp="$(mktemp "$HOME/.reich.conf.XXXXXX")" || return 1
    {
        printf 'REICH_NAME=%q\n' "$REICH_NAME"
        printf 'REICH_FONT=%q\n' "$REICH_FONT"
        printf 'REICH_LANG=%q\n' "$REICH_LANG"
    } > "$tmp" && chmod 600 "$tmp" && mv "$tmp" "$REICH_CONF"
}

_t() {
    case "$REICH_LANG:$1" in
        tr:free) echo "boş" ;; ru:free) echo "свободно" ;; *:free) echo "free" ;;
        tr:file) echo "file" ;; ru:file) echo "файлов" ;; *:file) echo "file" ;;
        tr:folder) echo "folder" ;; ru:folder) echo "папок" ;; *:folder) echo "folder" ;;
        tr:enter_name) echo "Banner ismini yazın" ;;
        ru:enter_name) echo "Введите имя баннера" ;;
        *:enter_name) echo "Enter banner name" ;;
        tr:choose_font) echo "Font seçin [1-3]" ;;
        ru:choose_font) echo "Выберите шрифт [1-3]" ;;
        *:choose_font) echo "Choose font [1-3]" ;;
        tr:bad_name) echo "Geçersiz isim: 3-9 karakter, sadece İngilizce harf ve rakam" ;;
        ru:bad_name) echo "Недопустимое имя: 3-9 символов, только английские буквы и цифры" ;;
        *:bad_name) echo "Invalid name: 3-9 characters, English letters and numbers only" ;;
        tr:bad_choice) echo "Geçersiz seçim: 1, 2 veya 3 yazın" ;;
        ru:bad_choice) echo "Неверный выбор: введите 1, 2 или 3" ;;
        *:bad_choice) echo "Invalid choice: enter 1, 2 or 3" ;;
        tr:saved) echo "Kaydedildi." ;; ru:saved) echo "Сохранено." ;; *:saved) echo "Saved." ;;
        tr:select_lang) echo "Dil seçin" ;;
        ru:select_lang) echo "Выберите язык" ;;
        *:select_lang) echo "Select language" ;;
        tr:no_figlet) echo "figlet kurulu değil: pkg install figlet" ;;
        ru:no_figlet) echo "figlet не установлен: pkg install figlet" ;;
        *:no_figlet) echo "figlet is not installed: pkg install figlet" ;;
        tr:lines) echo "satır" ;; ru:lines) echo "строк" ;; *:lines) echo "lines" ;;
        tr:clear_q) echo "silinecek. Devam edilsin mi? [e/h]" ;;
        ru:clear_q) echo "будет очищен. Продолжить? [y/n]" ;;
        *:clear_q) echo "will be cleared. Continue? [y/n]" ;;
        tr:not_exist) echo "yok. Oluşturulsun mu? [e/h]" ;;
        ru:not_exist) echo "не существует. Создать? [y/n]" ;;
        *:not_exist) echo "does not exist. Create it? [y/n]" ;;
        tr:danger) echo "Uyarı: bu dosyada yıkıcı bir komut var." ;;
        ru:danger) echo "Внимание: в этом файле есть разрушительная команда." ;;
        *:danger) echo "Warning: this file contains a destructive command." ;;
        tr:type_yes) echo "Devam etmek için evet yazın" ;;
        ru:type_yes) echo "Введите yes, чтобы продолжить" ;;
        *:type_yes) echo "Type yes to continue" ;;
        tr:yes_word) echo "evet" ;; *:yes_word) echo "yes" ;;
        tr:unknown_type) echo "bilinmeyen dosya türü" ;;
        ru:unknown_type) echo "неизвестный тип файла" ;;
        *:unknown_type) echo "unknown file type" ;;
        tr:usage_file) echo "dosya adı gerekli" ;;
        ru:usage_file) echo "нужно имя файла" ;;
        *:usage_file) echo "file name required" ;;
    esac
}

_reich_yes() {
    case "$1" in y|Y|e|E) return 0 ;; *) return 1 ;; esac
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

_reich_figlet() {
    local font="$1" text="$2"
    case "$font" in
        1) figlet -f "ANSI Shadow" "$text" 2>/dev/null || figlet -f shadow "$text" 2>/dev/null || figlet "$text" ;;
        2) figlet -f big "$text" 2>/dev/null || figlet "$text" ;;
        3) figlet -f slant "$text" 2>/dev/null || figlet "$text" ;;
    esac
}

_reich_font_label() {
    case "$1" in
        1) echo "ANSI Shadow" ;; 2) echo "Big" ;; 3) echo "Slant" ;;
    esac
}

_reich_gradient() {
    local colors=(255 217 210 203 196 196 160)
    local trails=("░▒▓" "▓▒░" "▒░ " "░  " "   " "   " "   ")
    local i=0 line idx
    while IFS= read -r line; do
        idx=$(( i < ${#colors[@]} ? i : ${#colors[@]} - 1 ))
        printf '\033[38;5;88m%s\033[3;38;5;%sm%s\033[0m\n' \
            "${trails[$idx]}" "${colors[$idx]}" "$line"
        i=$((i + 1))
    done
}

_reich_banner() {
    command -v figlet >/dev/null 2>&1 || { echo "$(_t no_figlet)"; return; }
    local red=$'\033[38;5;196m' reset=$'\033[0m'
    local width=53 line free
    line="$(printf '─%.0s' $(seq 1 $width))"
    free="$(df -h "$HOME" | awk 'NR==2 {print $4}')"
    printf '\033]12;#0000CD\007'
    echo "${red}╭${line}╮${reset}"
    _reich_figlet "$REICH_FONT" "$REICH_NAME" | _reich_gradient | sed "s/^/${red}│${reset} /"
    echo "${red}│${reset}"
    echo "${red}╰─[ ${reset}$(date +%d) $(_reich_month) ◆ $(date +%H:%M) ${red}]─[ ${reset}$free $(_t free) ${red}]${reset}"
    echo
}

banner() {
    command -v figlet >/dev/null 2>&1 || { echo "$(_t no_figlet)"; return 1; }
    local name choice i
    printf '%s: ' "$(_t enter_name)"
    read -r name
    name="${name^^}"
    if ! [[ "$name" =~ ^[A-Z0-9]{3,9}$ ]]; then
        echo "$(_t bad_name)"; return 1
    fi
    for i in 1 2 3; do
        echo
        printf '\033[38;5;196m  [%s] %s\033[0m\n' "$i" "$(_reich_font_label "$i")"
        echo
        _reich_figlet "$i" "$name" | _reich_gradient
    done
    echo
    printf '%s: ' "$(_t choose_font)"
    read -r choice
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
    echo "  $(_t select_lang):"
    echo
    echo "    1) Türkçe"
    echo "    2) English"
    echo "    3) Русский"
    echo
    printf '  [1-3]: '
    read -r choice
    case "$choice" in
        1) REICH_LANG="tr" ;; 2) REICH_LANG="en" ;; 3) REICH_LANG="ru" ;;
        *) echo "$(_t bad_choice)"; return 1 ;;
    esac
    _reich_save || return 1
    echo "  $(_t saved)"
    echo
    _reich_banner
}

_reich_prompt() {
    local files folders
    files=$(find . -maxdepth 1 -type f 2>/dev/null | wc -l)
    folders=$(find . -maxdepth 1 -mindepth 1 -type d 2>/dev/null | wc -l)
    printf '\033]12;#0000CD\007'
    PS1="\[\033[38;5;196m\]╭──[ \[\033[1;37m\]root\[\033[38;5;196m\]@\[\033[1;38;5;226m\]termux\[\033[0;38;5;196m\] ]─[ \[\033[1;38;5;39m\]\w\[\033[0;38;5;196m\] ]─[ \[\033[0;37m\]$files $(_t file) · $folders $(_t folder)\[\033[38;5;196m\] ]\n\[\033[38;5;21m\]╰──╼ \[\033[1;38;5;82m\]#\[\033[0m\] "
}
PROMPT_COMMAND="_reich_prompt"

ll() {
    case "${1:-}" in
        -t) ls -lt --color=auto ;;
        -s) ls -lS --color=auto ;;
        "") ls -l --color=auto ;;
        *)  ls -ld --color=auto "$1"* 2>/dev/null || ls -l --color=auto "$1" ;;
    esac
}

refresh() {
    [ -n "${1:-}" ] || { echo "refresh: $(_t usage_file)"; return 1; }
    if [ -f "$1" ]; then
        printf '%s (%s, %s %s) %s: ' "$1" "$(du -h "$1" | cut -f1)" \
            "$(wc -l < "$1")" "$(_t lines)" "$(_t clear_q)"
        read -r answer
        _reich_yes "$answer" || return 0
    fi
    : > "$1"
    case "$1" in
        *.py) printf '#!/usr/bin/env python3\n' > "$1"; chmod +x "$1" ;;
        *.sh) printf '#!/data/data/com.termux/files/usr/bin/bash\n' > "$1"; chmod +x "$1" ;;
    esac
    nano "$1"
}

view() {
    [ -n "${1:-}" ] || { echo "view: $(_t usage_file)"; return 1; }
    if [ ! -f "$1" ]; then
        printf '%s %s: ' "$1" "$(_t not_exist)"
        read -r answer
        _reich_yes "$answer" || return 0
        : > "$1"
    fi
    local before after
    before=$(wc -l < "$1")
    echo "$1: $before $(_t lines), $(du -h "$1" | cut -f1)"
    nano "$1"
    after=$(wc -l < "$1")
    echo "$1: $before -> $after $(_t lines)"
}

run() {
    [ -n "${1:-}" ] && [ -f "$1" ] || { echo "run: $(_t usage_file)"; return 1; }
    local file="$1"; shift
    if grep -Eq 'rm[[:space:]]+-[a-z]*r[a-z]*f|mkfs|dd[[:space:]].*of=/dev' "$file"; then
        echo "$(_t danger)"
        printf '%s: ' "$(_t type_yes)"
        read -r answer
        [ "$answer" = "$(_t yes_word)" ] || return 0
    fi
    case "$file" in
        *.py) python3 -m py_compile "$file" && python3 "$file" "$@" ;;
        *.sh) bash -n "$file" && bash "$file" "$@" ;;
        *.js) node --check "$file" && node "$file" "$@" ;;
        *.php) php -l "$file" >/dev/null && php "$file" "$@" ;;
        *.rb) ruby -c "$file" >/dev/null && ruby "$file" "$@" ;;
        *.pl) perl -c "$file" >/dev/null 2>&1 && perl "$file" "$@" ;;
        *.lua) lua "$file" "$@" ;;
        *) echo "run: $(_t unknown_type): $file"; return 1 ;;
    esac
}

help() {
    echo
    case "$REICH_LANG" in
        tr)
            echo "  ll [isim|-t|-s]   Dosyaları boyut ve tarihle listeler"
            echo "  refresh <dosya>   Dosyayı siler ve nano ile açar"
            echo "  view <dosya>      Dosyayı silmeden nano ile açar"
            echo "  run <dosya>       Dosyayı kontrol edip çalıştırır"
            echo "  banner            Banner ismini ve fontunu değiştirir"
            echo "  languages         Arayüz dilini değiştirir"
            echo "  help              Bu menüyü gösterir"
            ;;
        ru)
            echo "  ll [имя|-t|-s]    Список файлов с размером и датой"
            echo "  refresh <файл>    Очистить файл и открыть в nano"
            echo "  view <файл>       Открыть файл в nano без очистки"
            echo "  run <файл>        Проверить и запустить файл"
            echo "  banner            Изменить имя и шрифт баннера"
            echo "  languages         Изменить язык интерфейса"
            echo "  help              Показать это меню"
            ;;
        *)
            echo "  ll [name|-t|-s]   List files with size and date"
            echo "  refresh <file>    Clear a file and open it in nano"
            echo "  view <file>       Open a file in nano without clearing it"
            echo "  run <file>        Check and run a file"
            echo "  banner            Change banner name and font"
            echo "  languages         Change interface language"
            echo "  help              Show this menu"
            ;;
    esac
    echo
}

_reich_load
_reich_banner