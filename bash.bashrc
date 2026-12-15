
# REICH

REICH_CONF="$HOME/.reich.conf"
REICH_NAME="REICH"
REICH_FONT="1"
REICH_LANG="en"

_REICH_CMD_START=""
_REICH_CMD_ACTIVE=0
_REICH_LAST_DUR=""

_reich_load() {
    [ -f "$REICH_CONF" ] || return 0
    local key value
    while IFS='=' read -r key value; do
        value="${value%\'}"; value="${value#\'}"
        value="${value%\"}"; value="${value#\"}"
        case "$key" in
            REICH_NAME)
                [[ "$value" =~ ^[A-Z0-9]{3,9}$ ]] && REICH_NAME="$value"
                ;;
            REICH_FONT)
                [[ "$value" =~ ^[1-3]$ ]] && REICH_FONT="$value"
                ;;
            REICH_LANG)
                [[ "$value" =~ ^(tr|en|ru)$ ]] && REICH_LANG="$value"
                ;;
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
        tr:file) echo "dosya" ;; ru:file) echo "файлов" ;; *:file) echo "file" ;;
        tr:folder) echo "klasör" ;; ru:folder) echo "папок" ;; *:folder) echo "folder" ;;
        tr:folders_sec) echo "KLASÖRLER" ;; ru:folders_sec) echo "ПАПКИ" ;; *:folders_sec) echo "FOLDERS" ;;
        tr:files_sec) echo "DOSYALAR" ;; ru:files_sec) echo "ФАЙЛЫ" ;; *:files_sec) echo "FILES" ;;
        tr:none) echo "yok" ;; ru:none) echo "нет" ;; *:none) echo "none" ;;
        tr:enter_name) echo "Banner ismini yazın" ;;
        ru:enter_name) echo "Введите имя баннера" ;;
        *:enter_name) echo "Enter banner name" ;;
        tr:choose_font) echo "Font seçin [1-3]" ;;
        ru:choose_font) echo "Выберите шрифт [1-3]" ;;
        *:choose_font) echo "Choose font [1-3]" ;;
        tr:bad_name) echo "Geçersiz isim: 3-9 karakter, sadece İngilizce harf ve rakam" ;;
        ru:bad_name) echo "Недопустимое имя: 3-9 символов, только английские буквы и цифры" ;;
        *:bad_name) echo "Invalid name: 3-9 characters, English letters and numbers only" ;;
        tr:bad_choice) echo "Geçersiz seçim" ;;
        ru:bad_choice) echo "Неверный выбор" ;;
        *:bad_choice) echo "Invalid choice" ;;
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
        tr:select_file) echo "Dosya seçin, çıkmak için 0" ;;
        ru:select_file) echo "Выберите файл, 0 для выхода" ;;
        *:select_file) echo "Select a file, 0 to exit" ;;
        tr:cancelled) echo "İptal edildi." ;;
        ru:cancelled) echo "Отменено." ;;
        *:cancelled) echo "Cancelled." ;;
        tr:no_match) echo "ile başlayan dosya yok" ;;
        ru:no_match) echo "нет файлов, начинающихся с" ;;
        *:no_match) echo "no file starts with" ;;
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

_reich_now_ms() {
    if [ -n "${EPOCHREALTIME:-}" ]; then
        local sec frac
        sec="${EPOCHREALTIME%.*}"
        frac="${EPOCHREALTIME#*.}"
        frac="${frac:0:3}"
        while [ "${#frac}" -lt 3 ]; do frac="${frac}0"; done
        printf '%s%s\n' "$sec" "$((10#$frac))"
    else
        date +%s%3N 2>/dev/null || printf '%s000\n' "$(date +%s)"
    fi
}

_reich_timer_preexec() {
    [ "${BASH_COMMAND:-}" = "_reich_prompt" ] && return
    if [ "$_REICH_CMD_ACTIVE" -eq 0 ]; then
        _REICH_CMD_START="$(_reich_now_ms)"
        _REICH_CMD_ACTIVE=1
    fi
}

_reich_timer_finish() {
    _REICH_LAST_DUR=""
    if [ "$_REICH_CMD_ACTIVE" -eq 1 ] && [ -n "$_REICH_CMD_START" ]; then
        local end_ms diff_ms whole tenths
        end_ms="$(_reich_now_ms)"
        diff_ms=$(( end_ms - _REICH_CMD_START ))
        if [ "$diff_ms" -ge 5000 ]; then
            whole=$(( diff_ms / 1000 ))
            tenths=$(( (diff_ms % 1000) / 100 ))
            _REICH_LAST_DUR="${whole}.${tenths}s"
        fi
    fi
    _REICH_CMD_START=""
    _REICH_CMD_ACTIVE=0
}

trap '_reich_timer_preexec' DEBUG

_reich_figlet() {
    local font="$1" text="$2"
    local w=$(( ${COLUMNS:-80} - 6 ))
    [ "$w" -lt 20 ] && w=20
    case "$font" in
        1) figlet -w "$w" -f "ANSI Shadow" "$text" 2>/dev/null || figlet -w "$w" -f shadow "$text" 2>/dev/null || figlet -w "$w" "$text" ;;
        2) figlet -w "$w" -f big "$text" 2>/dev/null || figlet -w "$w" "$text" ;;
        3) figlet -w "$w" -f slant "$text" 2>/dev/null || figlet -w "$w" "$text" ;;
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
        printf '\033[38;5;88m%s\033[38;5;%sm%s\033[0m\n' "${trails[$idx]}" "${colors[$idx]}" "$line"
        i=$((i + 1))
    done
}

_reich_banner() {
    command -v figlet >/dev/null 2>&1 || { echo "$(_t no_figlet)"; return; }
    local red=$'\033[38;5;196m' reset=$'\033[0m' grey=$'\033[38;5;245m'
    local width=$(( ${COLUMNS:-80} - 2 )) line free
    [ "$width" -lt 20 ] && width=20
    line="$(printf '%*s' "$width" '' | tr ' ' '─')"
    free="$(df -h "$HOME" | awk 'NR==2 {print $4}')"
    printf '\033]12;#0000CD\007'
    echo "${red}╭${line}╮${reset}"
    _reich_figlet "$REICH_FONT" "$REICH_NAME" | _reich_gradient | sed "s/^/${red}│${reset} /"
    echo "${red}│${reset}"
    echo "${red}╰─[ ${grey}$(date +%d) $(_reich_month) ◆ $(date +%H:%M) ${red}]─[ ${grey}$free $(_t free) ${red}]${reset}"
    echo
}

banner() {
    command -v figlet >/dev/null 2>&1 || { echo "$(_t no_figlet)"; return 1; }
    local name choice i
    printf '%s: ' "$(_t enter_name)"; read -r name
    name="${name^^}"
    [[ "$name" =~ ^[A-Z0-9]{3,9}$ ]] || { echo "$(_t bad_name)"; return 1; }
    for i in 1 2 3; do
        echo; printf '\033[38;5;196m  [%s] %s\033[0m\n' "$i" "$(_reich_font_label "$i")"; echo
        _reich_figlet "$i" "$name" | _reich_gradient
    done
    echo; printf '%s: ' "$(_t choose_font)"; read -r choice
    case "$choice" in 1|2|3) ;; *) echo "$(_t bad_choice)"; return 1 ;; esac
    REICH_NAME="$name"; REICH_FONT="$choice"
    _reich_save || return 1
    echo "$(_t saved)"; echo; _reich_banner
}

languages() {
    local choice
    echo; echo "  $(_t select_lang):"; echo
    echo "    1) Türkçe"; echo "    2) English"; echo "    3) Русский"; echo
    printf '  [1-3]: '; read -r choice
    case "$choice" in
        1) REICH_LANG="tr" ;; 2) REICH_LANG="en" ;; 3) REICH_LANG="ru" ;;
        *) echo "$(_t bad_choice)"; return 1 ;;
    esac
    _reich_save || return 1
    echo "  $(_t saved)"; echo; _reich_banner
}

_reich_prompt() {
    _reich_timer_finish
    local files=0 folders=0 entry
    for entry in ./* .[!.]* ..?*; do
        [ -e "$entry" ] || continue
        if [ -d "$entry" ] && [ ! -L "$entry" ]; then
            folders=$((folders + 1))
        elif [ -f "$entry" ] || [ -L "$entry" ]; then
            files=$((files + 1))
        fi
    done

    local dur_seg=""
    if [ -n "$_REICH_LAST_DUR" ]; then
        dur_seg="─[ \[\033[1;38;5;214m\]${_REICH_LAST_DUR}\[\033[0;38;5;196m\] ]"
    fi

    printf '\033]12;#0000CD\007'
    PS1="\[\033[38;5;196m\]╭──[ \[\033[1;37m\]root\[\033[38;5;196m\]@\[\033[1;38;5;226m\]termux\[\033[0;38;5;196m\] ]─[ \[\033[1;38;5;39m\]\w\[\033[0;38;5;196m\] ]─[ \[\033[38;5;245m\]$files $(_t file) · $folders $(_t folder)\[\033[38;5;196m\] ]${dur_seg}\n\[\033[38;5;21m\]╰──╼ \[\033[1;38;5;82m\]# \[\033[38;5;21m\]"
}
PROMPT_COMMAND="_reich_prompt"

_reich_pick() {
    local query="$1" f choice i
    REICH_PICKED="$query"
    [ -f "$query" ] && return 0
    local matches=()
    for f in "$query"*; do [ -f "$f" ] && matches+=("$f"); done
    [ "${#matches[@]}" -eq 0 ] && return 2
    echo
    for i in "${!matches[@]}"; do
        printf '\033[38;5;196m  [%s]\033[0m \033[38;5;82m%s\033[0m \033[38;5;245m(%s)\033[0m\n' "$((i + 1))" "${matches[$i]}" "$(du -h "${matches[$i]}" | cut -f1)"
    done
    echo; printf '  %s [0-%s]: ' "$(_t select_file)" "${#matches[@]}"; read -r choice
    [ "$choice" = "0" ] && return 1
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#matches[@]}" ]; then
        echo "  $(_t bad_choice)"; return 1
    fi
    REICH_PICKED="${matches[$((choice - 1))]}"
    return 0
}

_reich_ll_group_pairs() {
    local item_color="$1" meta_color="$2" kind="$3"
    shift 3
    local items=("$@")
    local total="${#items[@]}"
    local idx=0 left right l_meta r_meta col_w=34

    if [ "$total" -eq 0 ]; then
        printf '   %b%s%b\n' "$meta_color" "$(_t none)" '\033[0m'
        return
    fi

    while [ "$idx" -lt "$total" ]; do
        left="${items[$idx]#./}"
        if [ "$kind" = "dir" ]; then
            l_meta="$(ls -ld -- "$left" 2>/dev/null | awk '{print $6" "$7}')"
        else
            l_meta="$(du -h -- "$left" 2>/dev/null | cut -f1)"
        fi

        if [ $((idx + 1)) -lt "$total" ]; then
            right="${items[$((idx + 1))]#./}"
            if [ "$kind" = "dir" ]; then
                r_meta="$(ls -ld -- "$right" 2>/dev/null | awk '{print $6" "$7}')"
            else
                r_meta="$(du -h -- "$right" 2>/dev/null | cut -f1)"
            fi
            printf '   %b%-*s%b %b[%s]%b    %b%s%b %b[%s]%b\n' \
                "$item_color" "$col_w" "$left" '\033[0m' \
                "$meta_color" "$l_meta" '\033[0m' \
                "$item_color" "$right" '\033[0m' \
                "$meta_color" "$r_meta" '\033[0m'
            idx=$((idx + 2))
        else
            printf '   %b%s%b %b[%s]%b\n' \
                "$item_color" "$left" '\033[0m' \
                "$meta_color" "$l_meta" '\033[0m'
            idx=$((idx + 1))
        fi
    done
}

ll() {
    local mode="" filter=""
    case "${1:-}" in
        -t|-s) mode="$1" ;;
        "") mode="" ;;
        *) filter="$1" ;;
    esac

    local muted_green=$'\033[38;5;71m'
    local soft_blue=$'\033[38;5;68m'
    local dim=$'\033[38;5;244m'
    local border=$'\033[38;5;196m'
    local reset=$'\033[0m'

    local dirs=() files=() raw_list=() item

    if [ -n "$filter" ]; then
        for item in "${filter}"*; do
            [ -e "$item" ] || continue
            raw_list+=("$item")
        done
    else
        case "$mode" in
            -t) mapfile -t raw_list < <(ls -1t 2>/dev/null) ;;
            -s) mapfile -t raw_list < <(ls -1S 2>/dev/null) ;;
            *)  mapfile -t raw_list < <(ls -1 2>/dev/null) ;;
        esac
    fi

    for item in "${raw_list[@]}"; do
        [ -e "$item" ] || continue
        if [ -d "$item" ]; then
            dirs+=("$item")
        elif [ -f "$item" ]; then
            files+=("$item")
        fi
    done

    echo
    printf '%b── %s (%s) ──%b\n\n' "$soft_blue" "$(_t folders_sec)" "${#dirs[@]}" "$reset"
    _reich_ll_group_pairs "$muted_green" "$dim" "dir" "${dirs[@]}"

    echo
    printf '%b── %s (%s) ──%b\n\n' "$border" "$(_t files_sec)" "${#files[@]}" "$reset"
    _reich_ll_group_pairs "$muted_green" "$dim" "file" "${files[@]}"
    echo
}

refresh() {
    [ -n "${1:-}" ] || { echo "refresh: $(_t usage_file)"; return 1; }
    _reich_pick "$1"; [ $? -eq 1 ] && { echo "  $(_t cancelled)"; return 0; }
    set -- "$REICH_PICKED"
    if [ -f "$1" ]; then
        printf '%s (%s, %s %s) %s: ' "$1" "$(du -h "$1" | cut -f1)" "$(wc -l < "$1")" "$(_t lines)" "$(_t clear_q)"
        read -r answer; _reich_yes "$answer" || return 0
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
    _reich_pick "$1"; [ $? -eq 1 ] && { echo "  $(_t cancelled)"; return 0; }
    set -- "$REICH_PICKED"
    if [ ! -f "$1" ]; then
        printf '%s %s: ' "$1" "$(_t not_exist)"; read -r answer
        _reich_yes "$answer" || return 0; : > "$1"
    fi
    local before after
    before=$(wc -l < "$1"); echo "$1: $before $(_t lines), $(du -h "$1" | cut -f1)"
    nano "$1"
    after=$(wc -l < "$1"); echo "$1: $before -> $after $(_t lines)"
}

run() {
    [ -n "${1:-}" ] || { echo "run: $(_t usage_file)"; return 1; }
    _reich_pick "$1"
    case $? in
        1) echo "  $(_t cancelled)"; return 0 ;;
        2) echo "run: $1 $(_t no_match)"; return 1 ;;
    esac
    set -- "$REICH_PICKED" "${@:2}"
    local file="$1"; shift
    if grep -Eq 'rm[[:space:]]+-[a-z]*r[a-z]*f|mkfs|dd[[:space:]].*of=/dev' "$file"; then
        echo "$(_t danger)"; printf '%s: ' "$(_t type_yes)"; read -r answer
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

complete -f view refresh run 2>/dev/null

help() {
    if [ "$#" -gt 0 ]; then
        builtin help "$@"
        return $?
    fi
    local red=$'\033[38;5;196m' green=$'\033[38;5;71m' reset=$'\033[0m'
    local width=$(( ${COLUMNS:-80} - 2 )) line
    [ "$width" -lt 20 ] && width=20
    line="$(printf '%*s' "$width" '' | tr ' ' '─')"
    echo; echo "${red}╭${line}╮${reset}"
    case "$REICH_LANG" in
        tr)
            echo "${red}│${reset}  ${green}ll${reset} [isim|-t|-s]"; echo "${red}│${reset}      Klasör ve dosyaları ayrı, 2'şerli gruplar halinde tam adıyla listeler"; echo "${red}│${reset}      ll        ll -t        ll -s"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}refresh${reset} <dosya>"; echo "${red}│${reset}      Dosyayı siler ve nano ile açar, önce onay sorar"; echo "${red}│${reset}      refresh or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}view${reset} <dosya>"; echo "${red}│${reset}      Dosyayı silmeden nano ile açar"; echo "${red}│${reset}      view or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}run${reset} <dosya>"; echo "${red}│${reset}      Dosyayı kontrol edip çalıştırır (5sn+ süre prompt'ta görünür)"; echo "${red}│${reset}      run or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}banner${reset}"; echo "${red}│${reset}      İsmi yazın, 3 font alt alta listelenir, seçin"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}languages${reset}"; echo "${red}│${reset}      Arayüz dilini değiştirir: Türkçe, English, Русский"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}help${reset}"; echo "${red}│${reset}      Bu menüyü gösterir" ;;
        ru)
            echo "${red}│${reset}  ${green}ll${reset} [имя|-t|-s]"; echo "${red}│${reset}      Папки и файлы раздельно группами по 2 с полными именами"; echo "${red}│${reset}      ll        ll -t        ll -s"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}refresh${reset} <файл>"; echo "${red}│${reset}      Очистить файл и открыть в nano, сначала спросит"; echo "${red}│${reset}      refresh or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}view${reset} <файл>"; echo "${red}│${reset}      Открыть файл в nano без очистки"; echo "${red}│${reset}      view or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}run${reset} <файл>"; echo "${red}│${reset}      Проверить и запустить файл (время >5с видно в строке)"; echo "${red}│${reset}      run or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}banner${reset}"; echo "${red}│${reset}      Введите имя, 3 шрифта покажутся списком, выберите"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}languages${reset}"; echo "${red}│${reset}      Изменить язык интерфейса: Türkçe, English, Русский"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}help${reset}"; echo "${red}│${reset}      Показать это меню" ;;
        *)
            echo "${red}│${reset}  ${green}ll${reset} [name|-t|-s]"; echo "${red}│${reset}      List folders and files separately in pairs with full names"; echo "${red}│${reset}      ll        ll -t        ll -s"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}refresh${reset} <file>"; echo "${red}│${reset}      Clear a file and open it in nano, asks first"; echo "${red}│${reset}      refresh or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}view${reset} <file>"; echo "${red}│${reset}      Open a file in nano without clearing it"; echo "${red}│${reset}      view or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}run${reset} <file>"; echo "${red}│${reset}      Check and run a file (5s+ duration shown in prompt)"; echo "${red}│${reset}      run or"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}banner${reset}"; echo "${red}│${reset}      Type a name, 3 fonts are listed, pick one"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}languages${reset}"; echo "${red}│${reset}      Change interface language: Türkçe, English, Русский"; echo "${red}│${reset}"
            echo "${red}│${reset}  ${green}help${reset}"; echo "${red}│${reset}      Show this menu" ;;
    esac
    echo "${red}╰${line}╯${reset}"; echo
}

_reich_load
_reich_banner