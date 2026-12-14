#!/data/data/com.termux/files/usr/bin/bash
# REICH kurulum sihirbazi
# Kullanim: bash install.sh
# bash.bashrc bu dosyayla ayni klasorde olmali.
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
KAYNAK="$SCRIPT_DIR/bash.bashrc"
HEDEF="$PREFIX/etc/bash.bashrc"
CONF="$HOME/.reich.conf"
ZAMAN="$(date '+%Y%m%d-%H%M%S')"
YEDEK="$HOME/.reich-yedek-$ZAMAN"
FONT_ADI="ANSI Shadow"
FONT_DOSYA="$PREFIX/share/figlet/$FONT_ADI.flf"

kirmizi=$'\e[38;5;196m'; yesil=$'\e[38;5;82m'; sari=$'\e[38;5;220m'; gri=$'\e[38;5;245m'; reset=$'\e[0m'

echo "${kirmizi}╭─[ REICH kurulum sihirbazı ]${reset}"

# 0) Termux mu?
if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX/etc" ]; then
  echo "${kirmizi}✗ Bu sihirbaz Termux için aga, PREFIX bulunamadı.${reset}"
  exit 1
fi

# 1) Kaynak dosya var mi, saglam mi?
if [ ! -f "$KAYNAK" ]; then
  echo "${kirmizi}✗ $KAYNAK bulunamadı aga.${reset}"
  echo "${gri}  install.sh ile bash.bashrc aynı klasörde olmalı.${reset}"
  echo "${gri}  Repo klasörünün içindeyken bash install.sh yaz.${reset}"
  exit 1
fi
if ! bash -n "$KAYNAK" 2>/dev/null; then
  echo "${kirmizi}✗ bash.bashrc bozuk, sözdizimi hatası var. Kurulum durdu, hiçbir şeye dokunulmadı.${reset}"
  exit 1
fi
echo "${yesil}✓${reset} bash.bashrc bulundu ve sağlam"

# 2) Zaten ayni mi?
if [ -f "$HEDEF" ] && cmp -s "$KAYNAK" "$HEDEF"; then
  echo "${sari}╭─[ Bu sürüm zaten kurulu, dosya değişmeyecek ]${reset}"
  YEDEK="(yedek alınmadı, dosya aynıydı)"
else
  # 3) Yedek al
  mkdir -p "$YEDEK"
  [ -f "$HEDEF" ] && cp "$HEDEF" "$YEDEK/bash.bashrc"
  [ -f "$CONF" ] && cp "$CONF" "$YEDEK/.reich.conf"
  echo "${yesil}✓${reset} Eski hâlin yedeği alındı: $YEDEK"

  # 4) Dosyayi degistir, hata olursa geri al
  if ! cp "$KAYNAK" "$HEDEF"; then
    echo "${kirmizi}✗ Kopyalama başarısız, eski dosya geri konuyor${reset}"
    [ -f "$YEDEK/bash.bashrc" ] && cp "$YEDEK/bash.bashrc" "$HEDEF"
    exit 1
  fi
  if ! bash -n "$HEDEF" 2>/dev/null; then
    echo "${kirmizi}✗ Yeni dosya bozuk çıktı, eski dosya geri konuyor${reset}"
    [ -f "$YEDEK/bash.bashrc" ] && cp "$YEDEK/bash.bashrc" "$HEDEF"
    exit 1
  fi
  echo "${yesil}✓${reset} bash.bashrc değiştirildi"
fi

# 5) Gerekli paketler
for paket in figlet nano curl; do
  if ! command -v "$paket" >/dev/null 2>&1; then
    echo "${gri}  $paket kuruluyor...${reset}"
    pkg install -y "$paket" >/dev/null 2>&1
  fi
done
command -v figlet >/dev/null 2>&1 && echo "${yesil}✓${reset} figlet hazır" || echo "${sari}⚠ figlet kurulamadı, banner REICH olarak kalacak${reset}"
command -v nano >/dev/null 2>&1 && echo "${yesil}✓${reset} nano hazır" || echo "${sari}⚠ nano kurulamadı, view ve refresh çalışmaz${reset}"

# 6) Banner fontu: figlet paketiyle gelmiyor, indirip dogrula
font_tamam=0
if command -v figlet >/dev/null 2>&1; then
  if figlet -f "$FONT_ADI" "REICH" >/dev/null 2>&1; then
    font_tamam=1
  else
    mkdir -p "$PREFIX/share/figlet"
    echo "${gri}  Banner fontu indiriliyor...${reset}"
    for adres in \
      "https://raw.githubusercontent.com/xero/figlet-fonts/master/ANSI%20Shadow.flf" \
      "https://raw.githubusercontent.com/cmatsuoka/figlet/master/fonts/ANSI%20Shadow.flf"
    do
      if command -v curl >/dev/null 2>&1; then
        curl -fsL --connect-timeout 10 "$adres" -o "$FONT_DOSYA" 2>/dev/null
      elif command -v wget >/dev/null 2>&1; then
        wget -q -T 10 "$adres" -O "$FONT_DOSYA" 2>/dev/null
      fi
      # Indirilen dosya gercekten calisiyor mu?
      if [ -s "$FONT_DOSYA" ] && figlet -f "$FONT_ADI" "REICH" >/dev/null 2>&1; then
        font_tamam=1
        break
      fi
      rm -f "$FONT_DOSYA"
    done
  fi
fi
if [ "$font_tamam" -eq 1 ]; then
  echo "${yesil}✓${reset} Banner fontu hazır"
else
  echo "${sari}⚠ Banner fontu indirilemedi aga, interneti kontrol edip sihirbazı tekrar çalıştır${reset}"
  echo "${gri}  O zamana kadar banner boş görünür, diğer her şey çalışır${reset}"
fi

# 7) Isim sor, onizle, kaydet
if [ -r "$CONF" ]; then
  eski_isim="$(sed -n 's/^REICH_NAME="\(.*\)"$/\1/p' "$CONF" | head -1)"
  [ -n "$eski_isim" ] && echo "${gri}  Şimdiki ismin: $eski_isim (aynı kalsın istersen yine yaz)${reset}"
fi

while true; do
  printf '%s╭─[ Bannerda yazacak ismin? (3-9 harf, İngilizce harf/rakam) ]%s ' "$sari" "$reset"
  read -r isim < /dev/tty
  isim="${isim^^}"
  if ! [[ "$isim" =~ ^[A-Z0-9]{3,9}$ ]]; then
    echo "${kirmizi}✗ Olmadı aga: 3-9 arası, sadece İngilizce harf ve rakam.${reset}"
    continue
  fi
  echo "${gri}  Önizleme:${reset}"
  if [ "$font_tamam" -eq 1 ]; then
    figlet -f "$FONT_ADI" "$isim"
  else
    echo "  $isim"
  fi
  printf '%s╭─[ %s olsun mu? [E/h] ]%s ' "$sari" "$isim" "$reset"
  read -r onay < /dev/tty
  case "$onay" in
    h|H) continue ;;
  esac
  break
done

printf 'REICH_NAME="%s"\n' "$isim" > "$CONF"
echo "${yesil}✓${reset} İsim kalıcı kaydedildi: $CONF"

echo "${kirmizi}╰─[ Kurulum bitti aga. Terminali kapatıp aç, bannerın gelsin ]${reset}"
echo "${gri}  Geri almak istersen yedeğin burada: $YEDEK${reset}"
echo "${gri}  Komutları görmek için help yaz.${reset}"