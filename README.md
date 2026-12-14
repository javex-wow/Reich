# REICH

Termux için hazır bir `bash.bashrc` yapılandırması. Banner, renkli prompt ve günlük işleri hızlandıran dört komut içerir: `ll`, `refresh`, `view`, `run`.

## Kurulum

pkg install git

git clone https://github.com/javex-wow/Reich.git

cd Reich

bash install.sh

Kurulum sihirbazı şunları yapar:

1. `bash.bashrc` dosyasını kontrol eder, bozuksa hiçbir şeye dokunmadan durur.
2. Mevcut `bash.bashrc` dosyanın yedeğini `~/.reich-yedek-TARIH` klasörüne alır.
3. Yeni dosyayı `$PREFIX/etc/bash.bashrc` konumuna kopyalar.
4. Gerekliyse `figlet` ve `nano` paketlerini kurar.
5. Bannerda görünecek ismi sorar, önizlemesini gösterir ve `~/.reich.conf` dosyasına kaydeder.

İsim 3-9 karakter arasında olmalı, sadece İngilizce harf ve rakam içerebilir.

Kurulum bitince terminal'e exit yaz ve termux'a tekrar gir. Komutların açıklaması için help yaz