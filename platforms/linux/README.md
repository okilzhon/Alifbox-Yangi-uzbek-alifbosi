# AlifboX • Linux

IBus va Fcitx5 uchun ikkita mustaqil modul bitta Rust yadrosidan foydalanadi. Ish stolingizda faol bo‘lgan tizimga mos **bitta** modulni tanlang. Ikkala xizmatni bir vaqtda ishga tushirish shart emas.

## Debian uchun paket

`dpkg --print-architecture` bilan arxitekturani tekshiring. GitHub relizida Debian 13 uchun `amd64` (Intel va AMD) hamda `arm64` paketlar bor. Boshqa tizimlarda manbadan yig‘ing. Yuklab olingan paket joylashgan papkada mos qatorni bajaring.

~~~sh
sudo apt install ./ibus-alifbox_0.1.0_arm64.deb
# yoki
sudo apt install ./fcitx5-alifbox_0.1.0_arm64.deb
~~~

Ishni saqlab, tizim seansidan chiqing va qayta kiring.

- **IBus** — GNOME klaviatura sozlamalarida yoki `ibus-setup` orqali Uzbek bo‘limidan AlifboX’ni qo‘shing. `ibus list-engine` ro‘yxatida `alifbox` ko‘rinishi kerak.
- **Fcitx5** — `fcitx5-configtool` dasturida AlifboX’ni qidiring. Zarur bo‘lsa, faqat joriy tilni ko‘rsatish filtrini olib tashlang. AlifboX’ni faol ro‘yxatga qo‘shing.

Ilovada tizimingizning kiritish usuli menyusidan AlifboX’ni tanlang. O‘chirish uchun oddiy klaviaturaga qayting, AlifboX’ni ro‘yxatdan olib tashlang va o‘rnatilgan paketga qarab `sudo apt remove ibus-alifbox` yoki `sudo apt remove fcitx5-alifbox` buyrug‘ini bajaring.

## Matn kiritish

| Harakat | Natija |
| --- | --- |
| `choy` + Space | `çoy` va bitta bo‘sh joy |
| `G'isht` + Space | `Ğişt` va bitta bo‘sh joy |
| `shahar` + Escape | `shahar` o‘zgarishsiz, bo‘sh joysiz |
| Backspace | Yozilayotgan so‘zning oxirgi Unicode belgisini olib tashlaydi |
| `choy` + Enter | `çoy` kiritiladi, Enter ilovaga uzatiladi |
| Tab yoki kursor tugmasi | Asl so‘zni kiritadi va tugmani ilovaga uzatadi |

Bo‘sh joygacha so‘z vaqtincha ko‘rsatiladi (preedit). 256 UTF-8 baytdan uzun token, raqam qatnashgan so‘z va yadro ogohlantirish bergan matn avtomatik o‘zgarmaydi. Matnni bevosita joylash va avval kiritilgan so‘zlarni tahrirlash konvertatsiyaga kirmaydi. Xizmat hujjatdan matn, almashuv buferi yoki global tugma tarixini o‘qimaydi.

IBus’da ilova oddiy matn, harf yoki ism maydonini bildirishi kerak. Fcitx5’da [maydon xususiyatlari](https://github.com/fcitx/fcitx5/blob/master/src/lib/fcitx-utils/capabilityflags.h) orasida harf, ism, imlo, ko‘p qatorli matn yoki so‘z to‘ldirish belgisi kerak. Har ikkala modulga preedit qo‘llovi kerak. Maxfiy va turi aniqlanmagan maydonlarda tugmalar ilovaga uzatiladi. Ilova maydon turini noto‘g‘ri bildirsa, himoya kafolatlanmaydi. Ayrim oddiy matn maydonlari ham yetarli ma’lumot bermasligi mumkin.

## Manbadan yig‘ish

Rustup va loyihaning Rust versiyasi kerak. Debian yoki Ubuntu’da `build-essential cmake pkg-config file` va tanlovga ko‘ra `libibus-1.0-dev ibus` yoki `libfcitx5core-dev fcitx5` paketlarini o‘rnating. Fedora’da `gcc-c++ cmake pkgconf-pkg-config` hamda `ibus-devel` yoki `fcitx5-devel` kerak.

Loyiha ildizidan quyidagi buyruqlarni bajaring. Fcitx5 uchun `adapter=fcitx5` tanlang.

~~~sh
adapter=ibus
sh platforms/linux/build.sh "$adapter"
(cd "target/linux-$adapter" && cpack -G DEB)
sudo apt install ./target/linux-"$adapter"/*.deb
~~~

RPM tizimida DEB bosqichi o‘rniga `cmake --install` bilan avval vaqtinchalik katalogga yig‘ib, distributivga mos paket tayyorlang. Ikkala modulni birga tekshirish uchun `sh platforms/linux/build.sh both` ishlaydi.

## Sinov

`cargo test --locked -p alifbox-linux` UTF-8 chegaralari va konvertatsiyani tekshiradi. CTest umumiy yozish holatini tekshiradi. Linux’da izolyatsiyalangan sinov uchun loyiha ildizida quyidagilarni bajaring.

~~~sh
cargo build --locked --release -p alifbox-linux
docker build -t alifbox-linux-test - < platforms/linux/Dockerfile
docker run --rm --network none \
  -v "$PWD/platforms/linux:/src:ro" \
  -v "$PWD/target/release/libalifbox_linux.a:/libalifbox_linux.a:ro" \
  -v "$PWD/LICENSE:/LICENSE:ro" \
  -v "$PWD/THIRD_PARTY_LICENSES.txt:/THIRD_PARTY_LICENSES.txt:ro" \
  alifbox-linux-test sh /src/tests/container.sh
~~~

Ish stolida alohida tekshirish uchun GTK va Qt muharririda, brauzerda hamda Telegram qoralamasida `choy` va Space yozing. Matn maydonlari orasida fokusni almashtiring. Parol sinovida faqat soxta matn ishlating. Distributiv, arxitektura, X11 yoki Wayland, ilova va kiritish usuli versiyasini qayd eting.

## Tekshiruv natijalari

| Muhit | IBus | Fcitx5 |
| --- | --- | --- |
| Debian 13 ARM64, Docker, Xvfb va D-Bus | Paket o‘rnatildi, yozish sinovi o‘tdi, paket olib tashlandi | Paket o‘rnatildi, yozish sinovi o‘tdi, paket olib tashlandi |
| Debian 13 x86-64, GitHub CI, Docker, Xvfb va D-Bus | Paket o‘rnatildi, yozish sinovi o‘tdi, paket olib tashlandi | Paket o‘rnatildi, yozish sinovi o‘tdi, paket olib tashlandi |
| Ubuntu, Fedora, Wayland va haqiqiy ish stoli ilovalari | Tekshirilmagan | Tekshirilmagan |

IBus 1.5.32 sinovida yangi kontekst uchun faqat standart FREE_FORM va nol hint berilganda xizmatga maydon turi xabari kelmadi. AlifboX bunday maydonda tugmalarni o‘tkazib yubordi. FREE_FORM bilan SPELLCHECK yoki aniq ALPHA xabari kelganda avtomatik rejim ishladi. Fcitx5 sinovida yolg‘iz Preedit yetarli bo‘lmadi, Preedit va Alpha birga berilganda avtomatik rejim ishladi.
