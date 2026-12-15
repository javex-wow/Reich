# REICH

REICH_CONF="$HOME/.reich.conf"
REICH_REPO_RAW="https://raw.githubusercontent.com/javex-wow/Reich/main"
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
            REICH_NAME) [[ "$value" =~ ^[A-Z0-9]{3,9}$ ]] && REICH_NAME="$value" ;;
            REICH_FONT) [[ "$value" =~ ^[1-3]$ ]] && REICH_FONT="$value" ;;
            REICH_LANG) [[ "$value" =~ ^(tr|en|ru)$ ]] && REICH_LANG="$value" ;;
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
        tr:none) echo "öğe yok" ;; ru:none) echo "пусто" ;; *:none) echo "empty" ;;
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
        tr:upd_avail) echo "GitHub üzerinde yeni bir REICH güncellemesi mevcut." ;;
        ru:upd_avail) echo "На GitHub доступно обновление REICH." ;;
        *:upd_avail) echo "A new REICH update is available on GitHub." ;;
        tr:upd_ask) echo "Ayarlar korunarak güncellensin mi? [e/h]" ;;
        ru:upd_ask) echo "Обновить с сохранением настроек? [y/n]" ;;
        *:upd_ask) echo "Update while keeping your settings? [y/n]" ;;
        tr:upd_done) echo "Güncelleme tamamlandı, ayarlar korundu." ;;
        ru:upd_done) echo "Обновление завершено, настройки сохранены." ;;
        *:upd_done) echo "Update completed, your settings were preserved." ;;
        tr:upd_fail) echo "Güncelleme doğrulanamadı, değişiklik yapılmadı." ;;
        ru:upd_fail) echo "Ошибка проверки обновления, изменения отменены." ;;
        *:upd_fail) echo "Update verification failed, nothing was changed." ;;
        tr:upd_latest) echo "REICH zaten güncel." ;;
        ru:upd_latest) echo "У вас уже последняя версия REICH." ;;
        *:upd_latest) echo "REICH is already up to date." ;;
        tr:upd_offline) echo "GitHub deposuna ulaşılamadı." ;;
        ru:upd_offline) echo "Не удалось подключиться к репозиторию GitHub." ;;
        *:upd_offline) echo "Could not reach the GitHub repository." ;;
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
        local clean="${EPOCHREALTIME//[^0-9]/}"
        clean="${clean:0:13}"
        [ -n "$clean" ] && { printf '%s\n' "$clean"; return; }
    fi
    date +%s%3N 2>/dev/null || printf '%s000\n' "$(date +%s)"
}

_reich_timer_preexec() {
    case "${BASH_COMMAND:-}" in
        _reich_prompt|_reich_timer_finish*) return ;;
    esac
    if [ "$_REICH_CMD_ACTIVE" -eq 0 ]; then
        _REICH_CMD_START="$(_reich_now_ms)"
        _REICH_CMD_ACTIVE=1
    fi
}

_reich_timer_finish() {
    _REICH_LAST_DUR=""
    if [ "$_REICH_CMD_ACTIVE" -eq 1 ] && [[ "$_REICH_CMD_START" =~ ^[0-9]+$ ]]; then
        local end_ms diff_ms whole tenths
        end_ms="$(_reich_now_ms)"
        if [[ "$end_ms" =~ ^[0-9]+$ ]] && [ "$end_ms" -ge "$_REICH_CMD_START" ]; then
            diff_ms=$(( end_ms - _REICH_CMD_START ))
            if [ "$diff_ms" -ge 3000 ]; then
                whole=$(( diff_ms / 1000 ))
                tenths=$(( (diff_ms % 1000) / 100 ))
                _REICH_LAST_DUR="${whole}.${tenths}s"
            fi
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
    line="$(printf '─%.0s' $(seq 1 $width))"
    free="$(df -h "$HOME" | awk 'NR==2 {print $4}')"
    printf '\033]12;#0000CD\007'
    echo "${red}╭${line}╮${reset}"
    _reich_figlet "$REICH_FONT" "$REICH_NAME" | _reich_gradient | sed "s/^/${red}│${reset} /"
    echo "${red}│${reset}"
    echo "${red}╰─[ ${grey}$(date +%d) $(_reich_month) ◆ $(date +%H:%M) ${red}]─[ ${grey}$free $(_t free) ${red}]${reset}"
    echo
}

_reich_check_update() {
    command -v curl >/dev/null 2>&1 || return 1
    [ -n "${PREFIX:-}" ] || return 1

    local target="$PREFIX/etc/bash.bashrc"
    local tmp_dir tmp_bash tmp_inst changed=0
    tmp_dir="$(mktemp -d "$HOME/.reich-upd.XXXXXX" 2>/dev/null)" || return 1
    tmp_bash="$tmp_dir/bash.bashrc"
    tmp_inst="$tmp_dir/install.sh"

    if ! curl -fsSL --connect-timeout 3 --max-time 6 "$REICH_REPO_RAW/bash.bashrc" -o "$tmp_bash" 2>/dev/null; then
        rm -rf "$tmp_dir"
        printf '  \033[38;5;245m%s\033[0m\n\n' "$(_t upd_offline)"
        return 1
    fi

    curl -fsSL --connect-timeout 3 --max-time 6 "$REICH_REPO_RAW/install.sh" -o "$tmp_inst" 2>/dev/null || true

    if [ ! -f "$target" ] || ! cmp -s "$tmp_bash" "$target"; then
        changed=1
    elif [ -f "$tmp_inst" ] && [ -f "$HOME/Reich/install.sh" ] && ! cmp -s "$tmp_inst" "$HOME/Reich/install.sh"; then
        changed=1
    fi

    if [ "$changed" -eq 0 ]; then
        rm -rf "$tmp_dir"
        printf '  \033[38;5;84m%s\033[0m\n\n' "$(_t upd_latest)"
        return 0
    fi

    local gold=$'\033[1;38;5;221m' red=$'\033[38;5;196m' green=$'\033[1;38;5;84m' reset=$'\033[0m'
    printf '  %s◆ %s%s\n' "$gold" "$(_t upd_avail)" "$reset"
    printf '  %s%s: %s' "$red" "$(_t upd_ask)" "$reset"
    local answer
    read -r answer
    if ! _reich_yes "$answer"; then
        rm -rf "$tmp_dir"
        printf '  %s\n\n' "$(_t cancelled)"
        return 0
    fi

    if ! bash -n "$tmp_bash" 2>/dev/null; then
        rm -rf "$tmp_dir"
        printf '  %s%s%s\n\n' "$red" "$(_t upd_fail)" "$reset"
        return 1
    fi

    local backup="$HOME/.reich-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup"
    [ -f "$target" ] && cp "$target" "$backup/bash.bashrc"
    [ -f "$REICH_CONF" ] && cp "$REICH_CONF" "$backup/.reich.conf"

    cp "$tmp_bash" "$target"
    if [ -f "$tmp_inst" ] && [ -d "$HOME/Reich" ] && bash -n "$tmp_inst" 2>/dev/null; then
        cp "$tmp_inst" "$HOME/Reich/install.sh"
        chmod +x "$HOME/Reich/install.sh"
        cp "$tmp_bash" "$HOME/Reich/bash.bashrc"
    fi

    _reich_save
    rm -rf "$tmp_dir"

    printf '  %s%s%s\n\n' "$green" "$(_t upd_done)" "$reset"
    exec bash
}

update() {
    echo
    _reich_check_update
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
    PS1="\[\033[38;5;196m\]╭──[ \[\033[1;37m\]root\[\033[38;5;196m\]@\[\033[1;38;5;226m\]termux\[\033[0;38;5;196m\] ]─[ \[\033[1;38;5;39m\]\w\[\033[0;38;5;196m\] ]─[ \[\033[38;5;245m\]$files $(_t file) · $folders $(_t folder)\[\033[38;5;196m\] ]${dur_seg}\n\[\033[38;5;21m\]╰──╼ \[\033[1;38;5;84m\]# \[\033[38;5;21m\]"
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
        printf '\033[38;5;196m  [%s]\033[0m \033[38;5;84m%s\033[0m \033[38;5;245m(%s)\033[0m\n' "$((i + 1))" "${matches[$i]}" "$(du -h "${matches[$i]}" | cut -f1)"
    done
    echo; printf '  %s [0-%s]: ' "$(_t select_file)" "${#matches[@]}"; read -r choice
    [ "$choice" = "0" ] && return 1
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#matches[@]}" ]; then
        echo "  $(_t bad_choice)"; return 1
    fi
    REICH_PICKED="${matches[$((choice - 1))]}"
    return 0
}

_reich_item_meta() {
    local target="$1" kind="$2"
    local mtime size
    mtime="$(date -r "$target" '+%d.%m.%Y %H:%M' 2>/dev/null)"
    if [ "$kind" = "dir" ]; then
        printf '%s' "$mtime"
    else
        size="$(du -h -- "$target" 2>/dev/null | cut -f1)"
        printf '%s · %s' "$size" "$mtime"
    fi
}

_reich_ll_box() {
    local title="$1" title_color="$2" item_color="$3" kind="$4"
    shift 4
    local items=("$@")
    local total="${#items[@]}"

    local red=$'\033[38;5;196m'
    local dim=$'\033[38;5;246m'
    local reset=$'\033[0m'

    local term_w="${COLUMNS:-60}"
    [ "$term_w" -lt 36 ] && term_w=36
    local inner_w=$(( term_w - 2 ))
    local line
    line="$(printf '─%.0s' $(seq 1 $inner_w))"

    local badge="${title} (${total})"
    local slot_w=$(( inner_w - 4 ))
    local pad_total=$(( slot_w - ${#badge} - 2 ))
    [ "$pad_total" -lt 2 ] && pad_total=2
    local left_pad=$(( pad_total / 2 ))
    local right_pad=$(( pad_total - left_pad ))

    local l_bar r_bar
    l_bar="$(printf '─%.0s' $(seq 1 $left_pad))"
    r_bar="$(printf '─%.0s' $(seq 1 $right_pad))"

    printf '%s╭─%s[ %s%s%s ]%s─╮%s\n' \
        "$red" "$l_bar" "$title_color" "$badge" "$red" "$r_bar" "$reset"

    if [ "$total" -eq 0 ]; then
        printf '%s│%s  %s%s%s\n' "$red" "$reset" "$dim" "$(_t none)" "$reset"
        printf '%s╰%s╯%s\n' "$red" "$line" "$reset"
        return
    fi

    local col_w=$(( (inner_w - 6) / 2 ))
    [ "$col_w" -lt 14 ] && col_w=14

    local idx=0 left right l_meta r_meta
    while [ "$idx" -lt "$total" ]; do
        left="${items[$idx]#./}"
        l_meta="$(_reich_item_meta "$left" "$kind")"

        if [ $((idx + 1)) -lt "$total" ]; then
            right="${items[$((idx + 1))]#./}"
            r_meta="$(_reich_item_meta "$right" "$kind")"

            if [ "${#left}" -ge "$col_w" ] || [ "${#right}" -ge "$col_w" ]; then
                printf '%s│%s  %s%s%s\n' "$red" "$reset" "$item_color" "$left" "$reset"
                printf '%s│%s    %s%s%s\n' "$red" "$reset" "$dim" "$l_meta" "$reset"
                printf '%s│%s  %s%s%s\n' "$red" "$reset" "$item_color" "$right" "$reset"
                printf '%s│%s    %s%s%s\n' "$red" "$reset" "$dim" "$r_meta" "$reset"
            else
                printf '%s│%s  %s%-*s%s  %s%s%s\n' \
                    "$red" "$reset" \
                    "$item_color" "$col_w" "$left" "$reset" \
                    "$item_color" "$right" "$reset"
                printf '%s│%s  %s%-*s%s  %s%s%s\n' \
                    "$red" "$reset" \
                    "$dim" "$col_w" "$l_meta" "$reset" \
                    "$dim" "$r_meta" "$reset"
            fi
            idx=$((idx + 2))
        else
            printf '%s│%s  %s%s%s\n' "$red" "$reset" "$item_color" "$left" "$reset"
            printf '%s│%s    %s%s%s\n' "$red" "$reset" "$dim" "$l_meta" "$reset"
            idx=$((idx + 1))
        fi

        if [ "$idx" -lt "$total" ]; then
            printf '%s│%s\n' "$red" "$reset"
        fi
    done

    printf '%s╰%s╯%s\n' "$red" "$line" "$reset"
}

ll() {
    local mode="" filter=""
    case "${1:-}" in
        -t|-s) mode="$1" ;;
        "") mode="" ;;
        *) filter="$1" ;;
    esac

    local bright_green=$'\033[1;38;5;84m'
    local dir_cyan=$'\033[1;38;5;45m'
    local file_gold=$'\033[1;38;5;221m'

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
    _reich_ll_box "$(_t folders_sec)" "$dir_cyan" "$bright_green" "dir" "${dirs[@]}"
    echo
    _reich_ll_box "$(_t files_sec)" "$file_gold" "$bright_green" "file" "${files[@]}"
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

_reich_help_item() {
    local cmd="$1" usage="$2" desc="$3" example="$4"
    local green=$'\033[1;38;5;84m'
    local cyan=$'\033[38;5;45m'
    local dim=$'\033[38;5;246m'
    local red=$'\033[38;5;196m'
    local reset=$'\033[0m'

    printf '%s│%s  %s%-12s%s %s%s%s\n' "$red" "$reset" "$green" "$cmd" "$reset" "$cyan" "$usage" "$reset"
    printf '%s│%s  %s%s%s\n' "$red" "$reset" "$reset" "$desc" "$reset"
    if [ -n "$example" ]; then
        printf '%s│%s  %s$ %s%s\n' "$red" "$reset" "$dim" "$example" "$reset"
    fi
}

help() {
    if [ "$#" -gt 0 ]; then
        builtin help "$@"
        return $?
    fi
    local red=$'\033[38;5;196m'
    local gold=$'\033[1;38;5;221m'
    local reset=$'\033[0m'
    local width=$(( ${COLUMNS:-80} - 2 )) line sep
    [ "$width" -lt 32 ] && width=32
    line="$(printf '─%.0s' $(seq 1 $width))"
    sep="$(printf '┄%.0s' $(seq 1 $((width - 2))))"

    local title="REICH COMMANDS"
    local pad=$(( width - ${#title} - 4 ))
    [ "$pad" -lt 2 ] && pad=2
    local l_p=$(( pad / 2 )) r_p=$(( pad - l_p ))

    echo
    printf '%s╭%s[ %s%s%s ]%s╮%s\n' \
        "$red" "$(printf '─%.0s' $(seq 1 $l_p))" "$gold" "$title" "$red" "$(printf '─%.0s' $(seq 1 $r_p))" "$reset"

    case "$REICH_LANG" in
        tr)
            _reich_help_item "ll" "[isim|-t|-s]" "Klasör ve dosyaları ayrı kutularda, tam adıyla, tarih ve boyutla listeler" "ll   ·   ll -t   ·   ll -s"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "refresh" "<dosya>" "Dosyayı sıfırlar ve nano ile açar, öncesinde onay ister" "refresh script.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "view" "<dosya>" "Dosyayı silmeden nano ile açar; satır değişimini gösterir" "view notes.txt"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "run" "<dosya>" "Sözdizimi kontrolü yapıp çalıştırır (3sn+ süre prompt'ta görünür)" "run app.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "banner" "" "Banner adını ve 3 font önizlemesini seçip kaydeder" "banner"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "languages" "" "Arayüz dilini değiştirir (Türkçe, English, Русский)" "languages"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "update" "" "GitHub deposunu kontrol eder ve ayarları koruyarak günceller" "update"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "help" "[komut]" "Bu komut menüsünü veya bash yardımını gösterir" "help"
            ;;
        ru)
            _reich_help_item "ll" "[имя|-t|-s]" "Папки и файлы отдельно в блоках с полными именами, датой и размером" "ll   ·   ll -t   ·   ll -s"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "refresh" "<файл>" "Очищает файл и открывает в nano, предварительно запрашивая подтверждение" "refresh script.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "view" "<файл>" "Открывает файл в nano без очистки и показывает изменение строк" "view notes.txt"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "run" "<файл>" "Проверяет синтаксис и запускает файл (>3с время видно в строке)" "run app.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "banner" "" "Выбирает имя баннера и сохраняет один из 3 шрифтов" "banner"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "languages" "" "Меняет язык интерфейса (Türkçe, English, Русский)" "languages"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "update" "" "Проверяет обновления на GitHub с сохранением настроек" "update"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "help" "[команда]" "Показывает это меню или встроенную справку bash" "help"
            ;;
        *)
            _reich_help_item "ll" "[name|-t|-s]" "List folders and files in separate boxes with full names, date and size" "ll   ·   ll -t   ·   ll -s"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "refresh" "<file>" "Clear a file and open it in nano, asking for confirmation first" "refresh script.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "view" "<file>" "Open a file in nano without clearing it; shows line delta" "view notes.txt"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "run" "<file>" "Check syntax and run a file (3s+ duration appears in prompt)" "run app.py"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "banner" "" "Set banner name and pick one of 3 rendered font previews" "banner"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "languages" "" "Switch interface language (Türkçe, English, Русский)" "languages"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "update" "" "Check GitHub for updates and apply while keeping your settings" "update"
            printf '%s│%s %s%s%s\n' "$red" "$reset" "$red" "$sep" "$reset"
            _reich_help_item "help" "[command]" "Show this command menu or built-in bash help" "help"
            ;;
    esac

    echo "${red}╰${line}╯${reset}"; echo
}

_reich_load
_reich_banner