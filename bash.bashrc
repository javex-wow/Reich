# shellcheck shell=bash
shopt -s histappend
shopt -s histverify
export HISTCONTROL=ignoreboth
PROMPT_DIRTRIM=2

# Banner (interactive shell only)
# Isim kurulum sihirbazinda sorulur, ~/.reich.conf dosyasina yazilir.
if [[ $- == *i* ]]; then
  __reich_isim="REICH"
  [ -r "$HOME/.reich.conf" ] && . "$HOME/.reich.conf"
  __reich_isim="${REICH_NAME:-$__reich_isim}"
  __reich_isim="${__reich_isim^^}"
  if [ ${#__reich_isim} -lt 3 ] || [ ${#__reich_isim} -gt 9 ]; then
    __reich_isim="REICH"
  fi
  if command -v figlet >/dev/null 2>&1; then
    mapfile -t __reich_satirlar < <(figlet -f "ANSI Shadow" "$__reich_isim")
  else
    __reich_satirlar=(
      "██████╗ ███████╗██╗ ██████╗██╗  ██╗"
      "██╔══██╗██╔════╝██║██╔════╝██║  ██║"
      "██████╔╝█████╗  ██║██║     ███████║"
      "██╔══██╗██╔══╝  ██║██║     ██╔══██║"
      "██║  ██║███████╗██║╚██████╗██║  ██║"
      "╚═╝  ╚═╝╚══════╝╚═╝ ╚═════╝╚═╝  ╚═╝"
    )
  fi
  __reich_genislik=0
  for __reich_s in "${__reich_satirlar[@]}"; do
    [ ${#__reich_s} -gt $__reich_genislik ] && __reich_genislik=${#__reich_s}
  done
  __reich_renkler=(255 210 203 196 196 196)
  __reich_golge=("░▒▓" " ░▒" "  ░▓" "   ▒" "    ░" "     ")
  __reich_golgerek=(88 88 124 124 160 160)
  printf '\e[38;5;196m╭%s╮\e[0m\n' "$(printf '─%.0s' $(seq 1 $((__reich_genislik+8))))"
  for __reich_i in "${!__reich_satirlar[@]}"; do
    __reich_s="${__reich_satirlar[$__reich_i]}"
    printf '\e[38;5;196m│ \e[38;5;%sm%s\e[38;5;%sm%-*s \e[38;5;196m│\e[0m\n' \
      "${__reich_golgerek[$__reich_i]:-160}" "${__reich_golge[$__reich_i]:-     }" \
      "${__reich_renkler[$__reich_i]:-196}" "$__reich_genislik" "$__reich_s"
  done
  __reich_aylar=(Oca Şub Mar Nis May Haz Tem Ağu Eyl Eki Kas Ara)
  read -r __reich_gun __reich_ay __reich_saat <<< "$(date '+%d %-m %H:%M')"
  printf '\e[38;5;196m╰─[ \e[38;5;245m%s %s ◆ %s \e[38;5;196m]─[ \e[38;5;245m%s boş \e[38;5;196m]\e[0m\n' \
    "$__reich_gun" "${__reich_aylar[__reich_ay-1]}" "$__reich_saat" "$(df -h ~ | awk 'NR==2{print $4}')"
  unset __reich_isim __reich_satirlar __reich_genislik __reich_renkler __reich_golge __reich_golgerek __reich_s __reich_i __reich_aylar __reich_gun __reich_ay __reich_saat
fi

# Live folder info: file/folder count, git branch, exit code
__reich() {
  local s=$? e f=0 d=0 b gitdir
  for e in *; do
    [ -e "$e" ] || continue
    if [ -d "$e" ]; then d=$((d+1)); else f=$((f+1)); fi
  done
  __info="$f file · $d folder"
  gitdir=.git
  [ -f .git ] && { read -r _ gitdir < .git; }
  if [ -f "$gitdir/HEAD" ]; then
    read -r _ b < "$gitdir/HEAD"
    __info="$__info · ${b##*/}"
  fi
  [ $s -ne 0 ] && __info="$__info · ✗$s"
  return $s
}
PROMPT_COMMAND=__reich

[[ $PS1 == '\s-\v\$ ' ]] && PS1='\n\[\e[1;31m\]╭──[ \[\e[37m\]root\[\e[31m\]@\[\e[33m\]termux \[\e[31m\]]─[ \[\e[36m\]\w \[\e[31m\]]─[ \[\e[37m\]${__info} \[\e[31m\]]\n╰──╼ \[\e[32m\]# \[\e[38;5;27m\]'
PS0=$'\e[0m'

ll() {
  local mode="" target="" a e total=0 newest="" newest_t=0
  for a in "$@"; do
    case $a in
      -t) mode=t ;;
      -s) mode=s ;;
      *) target=$a ;;
    esac
  done
  local -a entries=() dirs=() files=()
  if [ -z "$target" ]; then
    entries=(./*)
  elif [ -d "$target" ]; then
    entries=("$target"/*)
  else
    entries=(./"$target"*)
    [ -e "${entries[0]}" ] || { printf '\e[38;5;196m╭─[ %s ile başlayan yok ]\e[0m\n' "$target"; return 1; }
  fi
  local -A boyut=() zaman=()
  for e in "${entries[@]}"; do
    [ -e "$e" ] || continue
    if [ -d "$e" ]; then
      dirs+=("$e"); boyut["$e"]=$(du -sb "$e" 2>/dev/null | cut -f1)
    else
      files+=("$e"); boyut["$e"]=$(stat -c%s "$e")
    fi
    zaman["$e"]=$(stat -c%Y "$e")
    total=$((total + boyut["$e"]))
    [ "${zaman[$e]}" -gt "$newest_t" ] && { newest_t=${zaman[$e]}; newest=${e##*/}; }
  done
  [ ${#dirs[@]} -eq 0 ] && [ ${#files[@]} -eq 0 ] && { printf '\e[38;5;245m╭─[ boş klasör ]\e[0m\n'; return; }
  __reich_ll_sort() {
    local m=$1; shift; [ $# -eq 0 ] && return
    [ -z "$m" ] && { printf '%s\n' "$@"; return; }
    local p
    for p in "$@"; do
      if [ "$m" = t ]; then printf '%s\t%s\n' "${zaman[$p]}" "$p"
      else printf '%s\t%s\n' "${boyut[$p]}" "$p"; fi
    done | sort -t "$(printf '\t')" -k1,1nr | cut -f2-
  }
  [ ${#dirs[@]} -gt 0 ] && mapfile -t dirs < <(__reich_ll_sort "$mode" "${dirs[@]}")
  [ ${#files[@]} -gt 0 ] && mapfile -t files < <(__reich_ll_sort "$mode" "${files[@]}")
  __reich_ll_name() {
    local n=${1##*/}
    if [ ${#n} -gt 20 ]; then
      case $n in
        *.*) printf '%s….%s' "${n:0:15}" "${n##*.}" ;;
        *) printf '%s…' "${n:0:19}" ;;
      esac
    else printf '%s' "$n"; fi
  }
  __reich_ll_color() {
    [ -d "$1" ] && { printf '38;5;75'; return; }
    case ${1##*.} in
      py) printf '38;5;220' ;; sh) printf '38;5;82' ;;
      txt|md) printf '38;5;245' ;; json) printf '38;5;208' ;;
      zip|tar|gz) printf '38;5;141' ;; jpg|png) printf '38;5;213' ;;
      *) printf '1;37' ;;
    esac
  }
  __reich_ll_info() {
    printf '%s · %s' "$(numfmt --to=iec --suffix=B <<< "${boyut[$1]}")" "$(date -d "@${zaman[$1]}" '+%d.%m %H:%M')"
  }
  __reich_ll_group() {
    local title=$1; shift; [ $# -eq 0 ] && return
    printf '\e[38;5;196m╭─[ \e[38;5;245m%s · %s \e[38;5;196m]\e[0m\n' "$title" "$#"
    local -a items=("$@")
    local i
    for ((i=0; i<${#items[@]}; i+=2)); do
      printf '\e[%sm%-22s\e[0m' "$(__reich_ll_color "${items[i]}")" "$(__reich_ll_name "${items[i]}")"
      [ $((i+1)) -lt ${#items[@]} ] && printf '\e[%sm%-22s\e[0m' "$(__reich_ll_color "${items[i+1]}")" "$(__reich_ll_name "${items[i+1]}")"
      printf '\n\e[38;5;245m%-22s' "$(__reich_ll_info "${items[i]}")"
      [ $((i+1)) -lt ${#items[@]} ] && printf '%-22s' "$(__reich_ll_info "${items[i+1]}")"
      printf '\e[0m\n\n'
    done
  }
  __reich_ll_group folder "${dirs[@]}"
  __reich_ll_group file "${files[@]}"
  printf '\e[38;5;196m╰─[ \e[38;5;245mtoplam %s · en yeni %s \e[38;5;196m]\e[0m\n' "$(numfmt --to=iec --suffix=B <<< "$total")" "$newest"
  unset -f __reich_ll_sort __reich_ll_name __reich_ll_color __reich_ll_info __reich_ll_group
}

# Ortak secici: onekle baslayan dosyalar
__reich_sec() {
  local file=$1 dir base a i sec
  local -a matches=()
  [ -e "$file" ] && { printf '%s' "$file"; return; }
  dir=$(dirname "$file"); base=${file##*/}
  for a in "$dir/$base"*; do [ -f "$a" ] && matches+=("$a"); done
  [ ${#matches[@]} -eq 0 ] && { printf '%s' "$file"; return; }
  [ ${#matches[@]} -eq 1 ] && { printf '%s' "${matches[0]}"; return; }
  printf '\e[38;5;220m╭─[ "%s" ile başlayanlar, hangisi? ]\e[0m\n' "$base" >&2
  for i in "${!matches[@]}"; do
    printf '\e[38;5;245m  %s)\e[0m %s \e[38;5;245m· %s satır · %s\e[0m\n' "$((i+1))" "${matches[$i]##*/}" "$(wc -l < "${matches[$i]}")" "$(du -h "${matches[$i]}" | cut -f1)" >&2
  done
  printf '\e[38;5;245m  seçim (0 iptal): \e[0m' >&2
  read -r sec < /dev/tty
  case $sec in ''|0|*[!0-9]*) return 1 ;; esac
  [ "$sec" -gt ${#matches[@]} ] && return 1
  printf '%s' "${matches[$((sec-1))]}"
}

__reich_shebang() {
  [ -s "$1" ] || return
  case $1 in
    *.sh)
      head -1 "$1" | grep -q '^#!' || sed -i '1i #!/data/data/com.termux/files/usr/bin/bash' "$1"
      chmod +x "$1" ;;
    *.py)
      head -1 "$1" | grep -q '^#!' || sed -i '1i #!/data/data/com.termux/files/usr/bin/python' "$1"
      chmod +x "$1" ;;
  esac
}

refresh() {
  local file="" force=0 a ans old_lines=0
  for a in "$@"; do
    case $a in
      -f) force=1 ;;
      *) file=$a ;;
    esac
  done
  [ -z "$file" ] && { printf '\e[38;5;196m╭─[ kullanım: refresh dosya.sh ]\e[0m\n'; return 1; }
  [ -d "$file" ] && { printf '\e[38;5;196m╭─[ bu klasör aga, dosya ver ]\e[0m\n'; return 1; }
  file=$(__reich_sec "$file") || { printf '\e[38;5;245m╰─[ iptal edildi ]\e[0m\n'; return 1; }
  [ -d "$file" ] && { printf '\e[38;5;196m╭─[ bu klasör aga, dosya ver ]\e[0m\n'; return 1; }
  if [ -e "$file" ]; then
    old_lines=$(wc -l < "$file")
    printf '\e[38;5;220m╭─[ %s ]\e[0m\n' "$file"
    printf '\e[38;5;245m  %s satır · %s · %s\e[0m\n' "$old_lines" "$(du -h "$file" | cut -f1)" "$(date -d "@$(stat -c%Y "$file")" '+%d.%m %H:%M')"
    if [ $force -eq 0 ]; then
      printf '\e[38;5;220m  içi silinip nano ile açılsın mı? [E/h] \e[0m'
      read -r ans < /dev/tty
      case $ans in h|H) printf '\e[38;5;245m╰─[ iptal edildi, dosya duruyor ]\e[0m\n'; return 1 ;; esac
    fi
    : > "$file"
    printf '\e[38;5;82m✓ içi silindi: %s\e[0m\n' "$file"
  elif [ $force -eq 0 ]; then
    printf '\e[38;5;220m╭─[ %s yok, oluşturulup nano ile açılsın mı? [E/h] ]\e[0m ' "$file"
    read -r ans < /dev/tty
    case $ans in h|H) printf '\e[38;5;245m╰─[ iptal edildi ]\e[0m\n'; return 1 ;; esac
  fi
  mkdir -p "$(dirname "$file")"
  nano "$file"
  __reich_shebang "$file"
  if [ -s "$file" ]; then
    printf '\e[38;5;196m╰─[ \e[38;5;245m%s hazır · %s → %s satır · %s \e[38;5;196m]\e[0m\n' "$file" "$old_lines" "$(wc -l < "$file")" "$(du -h "$file" | cut -f1)"
  else
    printf '\e[38;5;245m╰─[ dosya boş bırakıldı: %s ]\e[0m\n' "$file"
  fi
}

view() {
  local file="$1" ans old_lines=0
  [ -z "$file" ] && { printf '\e[38;5;196m╭─[ kullanım: view dosya.sh ]\e[0m\n'; return 1; }
  [ -d "$file" ] && { printf '\e[38;5;196m╭─[ bu klasör aga, dosya ver ]\e[0m\n'; return 1; }
  file=$(__reich_sec "$file") || { printf '\e[38;5;245m╰─[ iptal edildi ]\e[0m\n'; return 1; }
  if [ ! -e "$file" ]; then
    printf '\e[38;5;220m╭─[ %s yok, oluşturulsun mu? [E/h] ]\e[0m ' "$file"
    read -r ans < /dev/tty
    case $ans in h|H) printf '\e[38;5;245m╰─[ iptal edildi ]\e[0m\n'; return 1 ;; esac
  else
    old_lines=$(wc -l < "$file")
    printf '\e[38;5;196m╭─[ \e[38;5;245m%s · %s satır · %s \e[38;5;196m]\e[0m\n' "$file" "$old_lines" "$(du -h "$file" | cut -f1)"
  fi
  printf '\e[38;5;220m╭─[ %s nano ile açılsın mı? [E/h] ]\e[0m ' "$file"
  read -r ans < /dev/tty
  case $ans in h|H) printf '\e[38;5;245m╰─[ nano açılmadı ]\e[0m\n'; return 1 ;; esac
  mkdir -p "$(dirname "$file")"
  nano "$file"
  __reich_shebang "$file"
  if [ -s "$file" ]; then
    printf '\e[38;5;196m╰─[ \e[38;5;245m%s · %s → %s satır \e[38;5;196m]\e[0m\n' "$file" "$old_lines" "$(wc -l < "$file")"
  else
    printf '\e[38;5;245m╰─[ dosya boş: %s ]\e[0m\n' "$file"
  fi
}

if [[ -x "/data/data/com.termux/files/usr/libexec/termux/command-not-found" ]]; then
  command_not_found_handle() {
    "/data/data/com.termux/files/usr/libexec/termux/command-not-found" "$1"
  }
fi

if [[ -r "/data/data/com.termux/files/usr/share/bash-completion/bash_completion" ]]; then
  . "/data/data/com.termux/files/usr/share/bash-completion/bash_completion"
fi

# --- run: akilli, onayli, guvenli calistirici ---
run() {
  local query="$1"
  [[ -z "$query" ]] && { echo "kullanım: run <isim|dosya> [argümanlar]"; return 1; }
  shift
  local kirmizi="" yesil="" sari="" reset=""
  if [[ -t 1 ]]; then
    kirmizi=$'\e[1;31m'; yesil=$'\e[1;32m'; sari=$'\e[1;33m'; reset=$'\e[0m'
  fi
  local -a adaylar=() tam=() diger=()
  local -A gorulen=()
  local f base stem
  if [[ -f "$query" ]]; then
    adaylar=("$query")
  elif [[ -f "$HOME/$query" ]]; then
    adaylar=("$HOME/$query")
  else
    while IFS= read -r -d '' f; do
      [[ -n "${gorulen[$f]:-}" ]] && continue
      gorulen["$f"]=1
      case "${f,,}" in
        *.py|*.sh|*.bash|*.zsh|*.js|*.mjs|*.cjs|*.php|*.rb|*.pl|*.lua) ;;
        *) continue ;;
      esac
      base="$(basename "$f")"; stem="${base%.*}"
      if [[ "${stem,,}" == "${query,,}" ]]; then tam+=("$f"); else diger+=("$f"); fi
    done < <(find "$PWD" "$HOME" -maxdepth 1 -type f -iname "$query*" -print0 2>/dev/null | sort -z)
    adaylar=("${tam[@]}" "${diger[@]}")
  fi
  (( ${#adaylar[@]} == 0 )) && { echo "╰─[ bulunamadı: $query ]"; return 1; }
  if (( ${#adaylar[@]} > 30 )); then
    echo "╰─[ ${#adaylar[@]} eşleşme çok fazla, ismi biraz uzat aga ]"; return 1
  fi
  local file=""
  if [[ -f "$query" || -f "$HOME/$query" ]]; then
    file="${adaylar[0]}"
  else
    echo "╭─[ \"$query\" ile başlayanlar, hangisi? ]"
    local i
    for i in "${!adaylar[@]}"; do
      printf "  %d) %s%s%s · %s satır · %s\n" "$((i+1))" "$kirmizi" "$(basename "${adaylar[$i]}")" "$reset" "$(wc -l < "${adaylar[$i]}")" "$(du -h "${adaylar[$i]}" | cut -f1)"
    done
    local secim
    read -r -p "  seçim (0 iptal): " secim
    [[ "$secim" == "0" ]] && { echo "╰─[ iptal ]"; return 0; }
    if ! [[ "$secim" =~ ^[0-9]+$ ]] || (( secim < 1 || secim > ${#adaylar[@]} )); then
      echo "╰─[ geçersiz seçim ]"; return 1
    fi
    file="${adaylar[$((secim-1))]}"
  fi
  grep -Iq . "$file" || { echo "╰─[ metin dosyası değil, çalıştırmıyorum ]"; return 1; }
  local ilk="" interp="" tur="" kaynak=""
  IFS= read -r ilk < "$file" || true
  case "$ilk" in
    '#!'*python*) interp=python; tur=Python ;;
    '#!'*node*)   interp=node;   tur=JavaScript ;;
    '#!'*bash*)   interp=bash;   tur=Bash ;;
    '#!'*zsh*)    interp=zsh;    tur=Zsh ;;
    '#!'*php*)    interp=php;    tur=PHP ;;
    '#!'*ruby*)   interp=ruby;   tur=Ruby ;;
    '#!'*perl*)   interp=perl;   tur=Perl ;;
    '#!'*lua*)    interp=lua;    tur=Lua ;;
    '#!'*sh*)     interp=sh;     tur=Shell ;;
  esac
  [[ -n "$interp" ]] && kaynak=shebang
  if [[ -z "$interp" ]]; then
    kaynak=uzantı
    case "${file,,}" in
      *.py)             interp=python; tur=Python ;;
      *.sh|*.bash)      interp=bash;   tur=Bash ;;
      *.zsh)            interp=zsh;    tur=Zsh ;;
      *.js|*.mjs|*.cjs) interp=node;   tur=JavaScript ;;
      *.php)            interp=php;    tur=PHP ;;
      *.rb)             interp=ruby;   tur=Ruby ;;
      *.pl)             interp=perl;   tur=Perl ;;
      *.lua)            interp=lua;    tur=Lua ;;
      *) echo "╰─[ desteklenmeyen tür ]"; return 1 ;;
    esac
  fi
  if ! command -v "$interp" >/dev/null; then
    local paket="$interp"; [[ "$interp" == "node" ]] && paket=nodejs
    echo "╰─[ $interp kurulu değil: pkg install $paket ]"; return 1
  fi
  case "$interp" in
    bash|sh|zsh) "$interp" -n "$file" ;;
    python) python -c 'import sys; compile(open(sys.argv[1],encoding="utf-8",errors="replace").read(),sys.argv[1],"exec")' "$file" ;;
    node)   node --check "$file" ;;
    php)    php -l "$file" >/dev/null ;;
    ruby)   ruby -c "$file" >/dev/null ;;
    perl)   perl -c "$file" >/dev/null 2>&1 ;;
    lua)    command -v luac >/dev/null && luac -p "$file" || true ;;
  esac || { echo "╰─[ sözdizimi hatası, çalıştırmıyorum ]"; return 1; }
  local risk
  risk="$(grep -nE 'rm[[:space:]]+-[a-zA-Z]*[rf][a-zA-Z]*[rf]|curl[^|]*\|[[:space:]]*(ba)?sh|wget[^|]*\|[[:space:]]*(ba)?sh|eval|chmod[[:space:]]+777|mkfs|dd[[:space:]]+if=' "$file" | head -n 5)"
  echo "╭─[ ${kirmizi}$(basename "$file")${reset} · $(wc -l < "$file") satır · $(du -h "$file" | cut -f1) ]"
  echo "│  tür: $tur ($kaynak) · yorumlayıcı: $interp · özet: $(sha256sum "$file" | cut -c1-12)"
  if [[ -n "$risk" ]]; then
    echo "│  ${sari}⚠ riskli satırlar:${reset}"
    echo "$risk" | sed 's/^/│    /'
  else
    echo "│  ${yesil}✓${reset} risk taraması temiz · sözdizimi tamam"
  fi
  printf "│  komut: %q %q" "$interp" "$file"
  local a; for a in "$@"; do printf " %q" "$a"; done; echo
  local onay
  if [[ -n "$risk" ]]; then
    read -r -p "╭─[ riskli dosya, eminsen evet yaz ] " onay
    [[ "${onay,,}" == "evet" ]] || { echo "╰─[ iptal ]"; return 0; }
  else
    read -r -p "╭─[ $(basename "$file") çalıştırılsın mı? [e/H] ] " onay
    [[ "${onay,,}" == "e" || "${onay,,}" == "evet" ]] || { echo "╰─[ iptal ]"; return 0; }
  fi
  local basla=$SECONDS
  "$interp" "$file" "$@"
  local kod=$?
  if (( kod == 0 )); then
    echo "╰─[ ${yesil}✓${reset} $(basename "$file") · çıkış kodu 0 · $((SECONDS-basla)) sn ]"
  else
    echo "╰─[ ${kirmizi}✗${reset} $(basename "$file") · çıkış kodu $kod · $((SECONDS-basla)) sn ]"
  fi
  return "$kod"
}

# REICH help
__reich_h_baslik() { printf '\n\033[1;36m╭─[ %s ]\033[0m\n' "$1"; }
__reich_h_satir() { printf '\033[36m│\033[0m  %s\n' "$1"; }
__reich_h_ornek() { printf '\033[36m│\033[0m  \033[1;33mÖrnek: %s\033[0m\n' "$1"; }
__reich_h_uyari() { printf '\033[36m│\033[0m  \033[1;31m%s\033[0m\n' "$1"; }
__reich_h_bos() { printf '\033[36m│\033[0m\n'; }

__reich_h_ll() {
  __reich_h_baslik "1 · ll"
  __reich_h_satir "Bulunduğun dizindeki dosya ve"
  __reich_h_satir "klasörleri listeler. Her dosya ve"
  __reich_h_satir "klasörün yanında boyutu ve en son"
  __reich_h_satir "ne zaman değiştirildiği yazar."
  __reich_h_satir "Klasörler ayrı renkte görünür."
  __reich_h_bos
  __reich_h_ornek "ll"
  __reich_h_satir "Bulunduğun dizindeki bütün dosya"
  __reich_h_satir "ve klasörleri listeler."
  __reich_h_bos
  __reich_h_ornek "ll ornek"
  __reich_h_satir "Bulunduğun dizinde ismi ornek ile"
  __reich_h_satir "başlayan dosya ve klasörleri listeler."
  __reich_h_satir "ornek bir klasörse onun içini listeler."
  __reich_h_bos
  __reich_h_ornek "ll -t"
  __reich_h_satir "Bulunduğun dizindeki dosya ve"
  __reich_h_satir "klasörleri, en son değişenden en"
  __reich_h_satir "eskiye doğru sıralayıp listeler."
  __reich_h_bos
  __reich_h_ornek "ll -s"
  __reich_h_satir "Bulunduğun dizindeki dosya ve"
  __reich_h_satir "klasörleri, en büyükten en küçüğe"
  __reich_h_satir "doğru sıralayıp listeler."
}

__reich_h_refresh() {
  __reich_h_baslik "2 · refresh"
  __reich_h_satir "Mevcut dosyanın içini komple siler,"
  __reich_h_satir "aynı isimle boş bir dosya bırakır"
  __reich_h_satir "ve düzenlemen için açar."
  __reich_h_bos
  __reich_h_ornek "refresh ornek_dosya.txt"
  __reich_h_satir "Hemen silmez. Önce dosyanın"
  __reich_h_satir "boyutunu, kaç satır olduğunu ve"
  __reich_h_satir "ne zaman değiştiğini gösterir."
  __reich_h_satir "Onay verirsen içini siler ve boş"
  __reich_h_satir "hâliyle açar. Hayır dersen dosya"
  __reich_h_satir "olduğu gibi durur."
  __reich_h_bos
  __reich_h_ornek "refresh yeni_dosya.py"
  __reich_h_satir "Böyle bir dosya yoksa boş olarak"
  __reich_h_satir "oluşturur ve açar. .py ve .sh"
  __reich_h_satir "dosyalarında ilk satırı kendisi"
  __reich_h_satir "yazar, çalıştırma iznini de verir."
  __reich_h_bos
  __reich_h_ornek "refresh ornek"
  __reich_h_satir "İsmi yarım yazarsan, bulunduğun"
  __reich_h_satir "dizinde ornek ile başlayan dosyaları"
  __reich_h_satir "listeler, hangisini sileceğini"
  __reich_h_satir "sen seçersin."
  __reich_h_bos
  __reich_h_uyari "Dikkat: Silinen yazılar geri gelmez."
}

__reich_h_view() {
  __reich_h_baslik "3 · view"
  __reich_h_satir "Dosyayı silmeden açar. Sadece"
  __reich_h_satir "bakmak için değil, bir nevi editör"
  __reich_h_satir "gibi çalışır. Dosyanın içindekileri"
  __reich_h_satir "görürsün, istersen yazıları"
  __reich_h_satir "değiştirir, ekler, silersin."
  __reich_h_satir "Yani hem view hem edit, ikisi bir"
  __reich_h_satir "arada: aç, gör, düzenle."
  __reich_h_bos
  __reich_h_ornek "view ornek_dosya.txt"
  __reich_h_satir "Önce dosyanın kaç satır ve ne kadar"
  __reich_h_satir "büyük olduğunu gösterir, açayım mı"
  __reich_h_satir "diye sorar. Açılınca düzenlersin,"
  __reich_h_satir "kaydedip çıkarsın. Kapatınca kaç"
  __reich_h_satir "satırdan kaç satıra çıktığını söyler."
  __reich_h_bos
  __reich_h_ornek "view ornek"
  __reich_h_satir "İsmi yarım yazarsan, bulunduğun"
  __reich_h_satir "dizinde ornek ile başlayan dosyaları"
  __reich_h_satir "listeler, hangisini açacağını"
  __reich_h_satir "sen seçersin."
}

__reich_h_run() {
  __reich_h_baslik "4 · run"
  __reich_h_satir "Dosyayı çalıştırır."
  __reich_h_bos
  __reich_h_ornek "run ornek_dosya.py"
  __reich_h_ornek "run ornek_dosya.sh"
  __reich_h_satir "Önce dosyanın kaç satır, ne kadar"
  __reich_h_satir "büyük ve hangi türde olduğunu"
  __reich_h_satir "gösterir. Python, Bash, JavaScript,"
  __reich_h_satir "PHP, Ruby, Perl ve Lua dosyalarını"
  __reich_h_satir "tanır."
  __reich_h_satir "Çalıştırayım mı diye sorar, e"
  __reich_h_satir "yazarsan çalıştırır."
  __reich_h_bos
  __reich_h_ornek "run ornek"
  __reich_h_satir "İsmi yarım yazarsan, bulunduğun"
  __reich_h_satir "dizinde ornek ile başlayanları"
  __reich_h_satir "listeler, hangisini çalıştıracağını"
  __reich_h_satir "sen seçersin."
  __reich_h_bos
  __reich_h_ornek "run ornek_dosya.py merhaba"
  __reich_h_satir "Dosya adından sonra yazdıkların"
  __reich_h_satir "dosyaya argüman olarak gider."
  __reich_h_bos
  __reich_h_satir "Çalıştırmadan önce yazım hatası"
  __reich_h_satir "var mı diye bakar."
  __reich_h_satir "Dosyanın içinde dosya veya klasör"
  __reich_h_satir "silme gibi tehlikeli bir komut varsa"
  __reich_h_satir "e yetmez, evet yazmanı ister."
  __reich_h_satir "Başka bir şey yazarsan çalıştırmadan"
  __reich_h_satir "iptal eder."
}

help() {
  case "$1" in
    ll) __reich_h_ll ;;
    refresh) __reich_h_refresh ;;
    view) __reich_h_view ;;
    run) __reich_h_run ;;
    "")
      printf '\n\033[1;35m╭─[ REICH · yardım ]\033[0m\n'
      __reich_h_satir "Hoş geldin. Bu ekranı tekrar görmek"
      __reich_h_satir "istersen help yazman yeterli."
      __reich_h_satir "Tek bir komuta bakmak istersen help ll"
      __reich_h_satir "gibi yaz, sadece o komut çıksın."
      __reich_h_ll; __reich_h_bos; __reich_h_bos
      __reich_h_refresh; __reich_h_bos; __reich_h_bos
      __reich_h_view; __reich_h_bos; __reich_h_bos
      __reich_h_run
      printf '\n\033[36m│\033[0m\n\033[36m│\033[0m\n'
      printf '\033[1;35m╰─[ Tekrar bakmak için: help ]\033[0m\n'
      ;;
    *) __reich_h_satir "Böyle bir komut yok. help yaz, listeyi gör." ;;
  esac
}
yardim() { help "$@"; }
