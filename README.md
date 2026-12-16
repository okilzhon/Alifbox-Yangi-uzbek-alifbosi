<p align="center"><b>O‘zbekcha</b> · <a href="README.en.md">English</a></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.png">
    <img src="docs/assets/banner-light.png" width="880" alt="AlifboX: O‘zbekiston → Özbekiston, choy, shahar → çoy, şahar, G‘isht → Ğişt">
  </picture>
</p>

<h3 align="center">Odatdagidek yozing, AlifboX yangi lotin harflariga o‘giradi.</h3>

<p align="center">
O‘zbek matnini 1995 yilgi lotin yozuvidan taklif etilgan 2026 yilgi lotin yozuviga va aksincha o‘giruvchi ochiq dastur.<br>
Veb-konvertor brauzerda ishlaydi, klaviaturalar esa so‘zni yozish paytida o‘giradi.<br>
Matn qurilmangizdan chiqmaydi.
</p>

<p align="center">
  <a href="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/tag/v0.1.0-beta"><img src="https://img.shields.io/github/v/release/okilzhon/Alifbox-Yangi-uzbek-alifbosi?include_prereleases&label=reliz&color=314ee7" alt="Reliz"></a>
  <img src="https://img.shields.io/badge/holat-beta-f59e0b" alt="Holat: beta">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/okilzhon/Alifbox-Yangi-uzbek-alifbosi?label=litsenziya&color=19765a" alt="Litsenziya: MIT"></a>
  <a href="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/actions/workflows/corpus.yml"><img src="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/actions/workflows/corpus.yml/badge.svg" alt="Imlo sinovlari"></a>
</p>

<p align="center">
  <a href="https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/"><img src="https://img.shields.io/badge/Onlayn_sinab_ko%E2%80%98rish-314EE7?style=for-the-badge" alt="Onlayn sinab ko‘rish"></a>
  &nbsp;
  <a href="#yuklab-olish"><img src="https://img.shields.io/badge/Yuklab_olish-151F3A?style=for-the-badge" alt="Yuklab olish"></a>
</p>

<p align="center">
  <a href="#yuklab-olish">Yuklab olish</a> ·
  <a href="#ornatish">O‘rnatish</a> ·
  <a href="#qanday-ishlaydi">Qanday ishlaydi</a> ·
  <a href="#misollar">Misollar</a> ·
  <a href="#maxfiylik">Maxfiylik</a> ·
  <a href="#savol-javob">Savol-javob</a> ·
  <a href="#yol-xaritasi">Yo‘l xaritasi</a> ·
  <a href="DEVELOPERS.md">Dasturchilar uchun</a>
</p>

> [!WARNING]
> **Beta.** Imlo qoidalarini til mutaxassisi hali tasdiqlamagan: 2026 yozuvi taklif sifatida ishlatiladi, AlifboX rasmiy manba emas. Klaviaturalar faqat emulyator, konteyner va bitta Mac’da sinalgan. Windows, macOS va Linux paketlarida ishonchli imzo yo‘q, Android APK loyiha kaliti bilan imzolangan. Muhim matnni o‘zingiz tekshiring.

## Yuklab olish

| Platforma | Yuklab olish | Sinov holati |
|---|---|---|
| <img src="docs/assets/icons/web.svg" width="16" height="16" alt=""> **Web**<br><sub>Brauzerda · oflayn ham ishlaydi</sub> | **[Saytni ochish](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/)** | Avtomatik: Chromium, WebKit, Firefox |
| <img src="https://cdn.simpleicons.org/android/6e7781" width="16" height="16" alt=""> **Android** 7.0+<br><sub>Klaviatura · 0.2.2</sub> | **[APK](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Android.apk)** | Emulyatorda avtomatik. Telefonda sinalmagan |
| <img src="docs/assets/icons/windows.svg" width="16" height="16" alt=""> **Windows** 10, 11<br><sub>Klaviatura (TSF) · 0.1.0</sub> | **[x64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Windows-x64.zip)** · **[ARM64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Windows-ARM64.zip)** | Windows’da hali sinalmagan |
| <img src="https://cdn.simpleicons.org/apple/6e7781" width="16" height="16" alt=""> **macOS** 13+<br><sub>Apple Silicon · 0.1.0</sub> | **[Klaviatura](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboXInput-arm64.zip)**<br>**[O‘girish oynasi](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-arm64.zip)** | Avtomatik va bitta Mac’da qo‘lda |
| <img src="https://cdn.simpleicons.org/linux/6e7781" width="16" height="16" alt=""> **Linux**<br><sub>Debian 13 · 0.1.0</sub> | IBus: **[amd64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/ibus-alifbox_0.1.0_amd64.deb)** · **[arm64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/ibus-alifbox_0.1.0_arm64.deb)**<br>Fcitx5: **[amd64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/fcitx5-alifbox_0.1.0_amd64.deb)** · **[arm64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/fcitx5-alifbox_0.1.0_arm64.deb)** | Debian 13 konteynerda avtomatik |
| <img src="https://cdn.simpleicons.org/apple/6e7781" width="16" height="16" alt=""> **iOS** 16+<br><sub>Klaviatura kengaytmasi</sub> | Tayyor paket yo‘q.<br>[Xcode orqali yig‘ish](platforms/ios/README.md) | Faqat mantiq sinovlari |
| **Shrift**<br><sub>Saytlar uchun · AlifboX Sans 1.0</sub> | **[WOFF2, TTF va CSS](fonts/alifbox-sans/README.md)** | Brauzerda ko‘rsatish: Chromium, WebKit, Firefox |

**Qaysi fayl?** Windows: Intel yoki AMD kompyuter uchun x64, ARM protsessorli kompyuter uchun ARM64. Linux: ish stolingizda IBus yoki Fcitx5 qaysi biri ishlasa, o‘shani va `dpkg --print-architecture` ko‘rsatgan arxitekturani tanlang.

Barcha fayllar va SHA-256 nazorat yig‘indilari: [v0.1.0-beta relizi](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/tag/v0.1.0-beta). Reliz raqami (`v0.1.0-beta`) butun loyihaga tegishli. Har bir paketning o‘z versiyasi bor: Android ilovasi 0.2.2, Linux paketlari va Rust yadrosi 0.1.0. Ular alohida yangilanadi.

## O‘rnatish

<details>
<summary><b>Web</b></summary>

[Saytni](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/) oching va matnni chap maydonga yozing yoki joylang. Birinchi ochilgandan so‘ng sayt internetsiz ham ishlaydi ([tafsilotlar](apps/web/README.md)).
</details>

<details>
<summary><b>Android</b></summary>

1. `AlifboX-Android.apk` ni telefonda yuklab oling va oching. Telefon noma’lum manbadan o‘rnatishga ruxsat so‘raydi: faqat shu fayl uchun ruxsat bering.
2. AlifboX ilovasini oching va **Klaviaturani yoqish** tugmasini bosing. Android har qanday klaviatura kiritilgan matnni ko‘ra olishi haqida ogohlantiradi: AlifboX internet ruxsatini so‘ramaydi.
3. Ilovaga qayting va **AlifboX’ni tanlash** tugmasini bosing.
4. Sinov maydonida `choy` yozib, bo‘sh joy bosing. `çoy` chiqishi kerak.
</details>

<details>
<summary><b>Windows</b></summary>

1. Windows sozlamalarida **Uzbek (Latin)** tilini qo‘shing.
2. ZIP’ni alohida papkaga oching. Oddiy PowerShell’da shu papkadan `.\Check.exe` ni ishga tushiring: `AlifboX COM smoke test OK` chiqishi kerak.
3. Administrator sifatida PowerShell oching, papkaga o‘ting va `.\Setup.ps1 Install` ni bajaring.
4. Uzbek (Latin) klaviaturalari ro‘yxatiga AlifboX’ni qo‘shing va **Win + Space** bilan tanlang.

Paket imzosiz: SmartScreen yoki PowerShell bajarish siyosati to‘xtatishi mumkin. Batafsil: [Windows yo‘riqnomasi](platforms/windows/README.md).
</details>

<details>
<summary><b>macOS</b></summary>

Ilovalar Apple notarizatsiyasidan o‘tmagan, shuning uchun birinchi ochishda macOS ularni to‘xtatadi.

- **Matn o‘girish oynasi.** ZIP’ni oching va `AlifboX.app` ni Applications papkasiga ko‘chiring. Ochishga urinib ko‘ring, so‘ng System Settings → Privacy & Security bo‘limida **Open Anyway** tugmasini bosing.
- **Klaviatura.** ZIP’ni oching, Finder’da Go → Go to Folder orqali `~/Library/Input Methods` papkasini oching va `AlifboXInput.app` ni shu yerga ko‘chiring. Hisobdan chiqib, qayta kiring. So‘ng System Settings → Keyboard → Text Input → Edit → **+** orqali AlifboX’ni qo‘shing.

Batafsil: [klaviatura yo‘riqnomasi](platforms/macos/InputMethod/README.md).
</details>

<details>
<summary><b>Linux (Debian 13)</b></summary>

`dpkg --print-architecture` bilan arxitekturani bilib oling. Ish stolingizda IBus ishlasa `ibus-alifbox`, Fcitx5 ishlasa `fcitx5-alifbox` ni o‘rnating:

```sh
sudo apt install ./ibus-alifbox_0.1.0_amd64.deb
```

So‘ng kiritish usuli menyusidan AlifboX’ni tanlang. Ubuntu va boshqa distributivlarda paket o‘rnatilmasligi mumkin: u holda [manba kodidan yig‘ing](platforms/linux/README.md).
</details>

<details>
<summary><b>iOS</b></summary>

Tayyor paket hali yo‘q. Xcode’da o‘zingiz yig‘ib o‘rnatishingiz mumkin: [iOS yo‘riqnomasi](platforms/ios/README.md).
</details>

## Qanday ishlaydi

1. Odatdagi yozuvda yozasiz: `o‘`, `g‘`, `sh`, `ch`.
2. Bo‘sh joy bosilganda AlifboX so‘zni yangi harflarga o‘giradi: `ö`, `ğ`, `ş`, `ç`. Veb-konvertor esa butun matnni yozish paytida o‘giradi.
3. Havolalar, e-pochta manzillari, @ bilan boshlanadigan nomlar va aralash yozuvli so‘zlar o‘zgarmaydi. Shubhali joylar veb-konvertorda belgilanadi.

<p align="center">
  <img src="docs/assets/demo-web.gif" width="760" alt="Veb-konvertor: chapda 1995 yozuvidagi matn, o‘ngda yozish paytida paydo bo‘ladigan 2026 yozuvi">
  <br><sub>Veb-konvertor. Chapda yozilgan matn o‘ngda darhol 2026 yozuvida chiqadi.</sub>
</p>

<p align="center">
  <img src="docs/assets/android-keyboard.png" width="280" alt="Android klaviaturasi: o‘zbekcha tezkor tugmalar va sinov maydonida çoy şahar o‘zbek matni">
  <br><sub>Android klaviaturasi. Yuqori qatorda o‘zbekcha tezkor tugmalar bor.</sub>
</p>

## Misollar

Faqat to‘rtta harf o‘zgaradi, qolganlari o‘z holicha qoladi.

| 1995 | 2026 |
|:---:|:---:|
| Oʻ oʻ | Ö ö |
| Gʻ gʻ | Ğ ğ |
| Sh sh | Ş ş |
| Ch ch | Ç ç |

| Avval (1995) | Keyin (2026) |
|---|---|
| O‘zbekiston uchun zamonaviy dasturiy yechimlar yaratish. | Özbekiston uçun zamonaviy dasturiy yeçimlar yaratiş. |
| G'isht va cho‘l | Ğişt va çöl |
| maʼno, Isʼhoq | maʼno, Isʼhoq (tutuq belgisi saqlanadi) |

Havolalar o‘zgarmaydi: `https://example.org/shahar` shundayligicha qoladi.

Teskari yo‘nalish ham bor:

| Avval (2026) | Keyin (1995) |
|---|---|
| ÇOY, Şahar | CHOY, Shahar |
| Özbekiston uçun | Oʻzbekiston uchun |

Misollar [sinov to‘plamidan](tests/corpus/latin.jsonl) olingan va til mutaxassisi ko‘rigini kutmoqda. Barcha qoidalar: [docs/rules-uz-latn.md](docs/rules-uz-latn.md).

## Maxfiylik

- Matn qurilmangizning o‘zida o‘giriladi. AlifboX matnni hech qayerga yubormaydi va konvertatsiya uchun server ishlatmaydi.
- Android klaviaturasi internet ruxsatini so‘ramaydi. iOS kengaytmasi «To‘liq ruxsat»ni so‘ramaydi.
- macOS klaviaturasi parol maydonlarida, terminal va parol menejerlarida o‘girmaydi.
- Veb-konvertor sahifasi GitHub Pages’dan yuklanadi. Yozilgan matn sahifadan tashqariga chiqmaydi.

## Savol-javob

<details>
<summary><b>2026 yozuvi rasmiy tasdiqlanganmi?</b></summary>

AlifboX rasmiy manba emas va davlat loyihasi emas. 2026 profilidagi harflar [qoidalar hujjatida](docs/rules-uz-latn.md) ko‘rsatilgan manbaga tayanadi, lekin imlo qoidalarini til mutaxassisi hali tasdiqlamagan. Rasmiy hujjatlar uchun rasmiy manbalarga tayaning.
</details>

<details>
<summary><b>Matnim internetga yuboriladimi?</b></summary>

Yo‘q. Konvertatsiya qurilmaning o‘zida bajariladi. Batafsil: [Maxfiylik](#maxfiylik).
</details>

<details>
<summary><b>Nega Windows yoki macOS ogohlantirish ko‘rsatadi?</b></summary>

Bu paketlarda ishonchli raqamli imzo yo‘q, macOS ilovalari esa Apple notarizatsiyasidan o‘tmagan. Yuklab olingan faylni reliz sahifasidagi `SHA256SUMS.txt` bilan solishtirib tekshirishingiz mumkin.
</details>

<details>
<summary><b>2026 yozuvidan 1995 yozuviga qaytarish mumkinmi?</b></summary>

Ha, veb-konvertorda yo‘nalishni almashtirish tugmasi bor. Klaviaturalar yozish paytida 1995 → 2026 yo‘nalishida o‘giradi.
</details>

<details>
<summary><b>Kirill yozuvi ham bormi?</b></summary>

Hozircha yo‘q. AlifboX faqat ikki lotin yozuvi orasida o‘giradi. Kirill ↔ lotin keyingi bosqichlar rejasida.
</details>

<details>
<summary><b>Noto‘g‘ri o‘girishni ko‘rsam nima qilay?</b></summary>

[Issues](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/issues) bo‘limida xabar qoldiring: asl matn, kutilgan natija va platformani yozing.
</details>

## Yo‘l xaritasi

- [x] Rust yadrosi, veb-konvertor va Android, Windows, macOS, Linux klaviaturalari (beta)
- [ ] Imlo misollarini til mutaxassisi bilan tasdiqlash
- [ ] Windows kompyuteri, iPhone va Android telefonlarda sinov
- [ ] iOS uchun tayyor paket
- [ ] Windows va macOS paketlarini ishonchli imzo bilan chiqarish
- [ ] Keyingi bosqichlar: kirill ↔ lotin, imlo tekshirish, shaxsiy lug‘at, TXT/MD/DOCX fayllar ([loyiha hujjati](ALIFBOX_PROJECT.md))

## Hissa qo‘shish

- Xato yoki noto‘g‘ri o‘girishni [Issues](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/issues) orqali yuboring.
- Imlo misollari [tests/corpus/latin.jsonl](tests/corpus/latin.jsonl) faylida. Yangi misol qo‘shishdan oldin [sinovlar yo‘riqnomasini](tests/README.md) o‘qing.
- Kodni o‘zgartirsangiz, [dasturchilar hujjatidagi](DEVELOPERS.md) sinovlarni ishga tushiring.

## Dasturchilar uchun

Rust yadrosi, WebAssembly va TypeScript SDK, har bir platformani yig‘ish va sinash buyruqlari: [DEVELOPERS.md](DEVELOPERS.md).

| Papka | Ichida |
|---|---|
| [`core/`](core) | Rust yadrosi: qoidalar va konvertatsiya |
| [`packages/`](packages) | WebAssembly adapteri va TypeScript SDK |
| [`apps/web/`](apps/web) | Veb-konvertor |
| [`platforms/`](platforms) | Android, iOS, macOS, Windows va Linux klaviaturalari |
| [`tests/`](tests) | Imlo misollari va sinov skriptlari |
| [`docs/`](docs) | Qoidalar hujjati |

## Litsenziya

[MIT](LICENSE). Kodni istalgan maqsadda ishlatish, o‘zgartirish va tarqatish mumkin. Litsenziya matni nusxalarda saqlanishi kerak. Uchinchi tomon kutubxonalari: [THIRD_PARTY_LICENSES.txt](THIRD_PARTY_LICENSES.txt). AlifboX Sans shrifti alohida litsenziyada: [SIL OFL 1.1](fonts/alifbox-sans/OFL.txt).
