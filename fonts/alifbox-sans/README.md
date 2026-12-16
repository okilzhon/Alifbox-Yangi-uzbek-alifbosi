# AlifboX Sans

O‘zbek lotin yozuvi uchun ochiq veb-shrift. Yangi (2026) va eski (1995) imloning barcha harflari bor: **Ç Ğ Ö Ş**, **ʻ ʼ**. Asosi [Inter 4.1](https://github.com/rsms/inter). Undan o‘zbek matniga kerakli 391 belgi olingan va shrift qayta nomlangan. Bitta fayl barcha qalinliklarni beradi: 100 dan 900 gacha.

[Namuna sahifa](demo.html): yuklab oling va brauzerda oching.

| Fayl | Nima uchun |
|---|---|
| `AlifboxSans-Variable.woff2`, `AlifboxSans-Variable-Italic.woff2` | Saytlar uchun. 100 KB va 110 KB |
| `AlifboxSans-Variable.ttf`, `AlifboxSans-Variable-Italic.ttf` | Kompyuterga o‘rnatish: Figma, Word, Photoshop |
| `alifbox-sans.css` | Saytga ulash uchun tayyor CSS |
| `OFL.txt` | Litsenziya |
| `build.py` | Shriftni Inter’dan qayta yig‘ish skripti |

## Saytga ulash

1. `alifbox-sans.css` va ikkita `.woff2` faylni saytingizdagi bitta papkaga nusxalang, masalan `/fonts/`.
2. HTML sahifaning `<head>` qismiga qo‘shing:

   ~~~html
   <link rel="stylesheet" href="/fonts/alifbox-sans.css">
   ~~~

3. CSS’da shriftni tanlang:

   ~~~css
   body { font-family: "AlifboX Sans", system-ui, sans-serif; }
   ~~~

Qalin matn uchun `font-weight: 700`, kursiv uchun `font-style: italic` yozing. Qalinlik 100 dan 900 gacha istalgan son bo‘lishi mumkin.

Next.js saytida `.woff2` fayllarni komponent yoniga qo‘ying va `next/font/local` bilan ulang:

~~~js
import localFont from 'next/font/local'

const alifbox = localFont({
  src: [
    { path: './AlifboxSans-Variable.woff2', weight: '100 900', style: 'normal' },
    { path: './AlifboxSans-Variable-Italic.woff2', weight: '100 900', style: 'italic' },
  ],
  display: 'swap',
})
// <html className={alifbox.className}>
~~~

Shriftni o‘z saytingizdan bering. Begona CDN orqali bersangiz, u har bir tashrifchining IP manzilini ko‘radi.

## Shrift matnni o‘girmaydi

Shrift faqat harflarni ko‘rsatadi. Eski imlodagi «oʻ», «gʻ», «sh», «ch» o‘zgarmay qoladi. Matnni yangi imloga [AlifboX konvertori](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/) yoki [SDK](../../packages/sdk/README.md) o‘giradi.

Shrift ichida «sh» ni «ş» qilib ko‘rsatish ataylab qilinmagan. Unda ekranda yangi harf ko‘rinadi, lekin matnning o‘zi eski bo‘lib qoladi. Qidiruv tizimlari, nusxa olish va ekran o‘quvchi dasturlar eski matnni ko‘radi. Havola, e-pochta va @nomlar ichidagi «sh» ham «ş» bo‘lib ko‘rinardi, konvertor esa ularga tegmaydi.

## Qamrov

Asosiy lotin, Latin-1, Latin Extended-A harflari, ʻ ʼ ‘ ’, konvertor qabul qiladigan Ș ș Ǧ ǧ variantlari, ajratilgan diakritik belgilar, tirelar, qo‘shtirnoqlar « » “ ” „, № € ™, oddiy strelkalar (↗ ham), ≤ ≥ ≠ ≈. Kirill harflari yo‘q. Ular uchraganda brauzer ro‘yxatdagi keyingi shriftni ishlatadi.

Sinov: Chromium, WebKit va Firefox namuna sahifani shu shrift bilan ko‘rsatdi. Chromium’da sahifadagi har bir belgi zaxira shriftga o‘tmasdan AlifboX Sans bilan chizildi.

## Litsenziya

[SIL Open Font License 1.1](OFL.txt). Asl harf dizayni: Rasmus Andersson va Inter loyihasi mualliflari. Shriftni saytlarda, hujjatlarda va ilovalarda bepul ishlatish, o‘zgartirish va tarqatish mumkin. Shriftning o‘zini alohida sotish mumkin emas. O‘zgartirilgan nusxa ham OFL ostida qoladi. Repozitoriyning MIT litsenziyasi bu papkaga tegishli emas.

## Qayta yig‘ish

[Inter-4.1.zip](https://github.com/rsms/inter/releases/tag/v4.1) arxividan (SHA-256 `9883fdd4a49d4fb66bd8177ba6625ef9a64aa45899767dde3d36aa425756b11e`) `InterVariable.ttf` va `InterVariable-Italic.ttf` fayllarini oling:

~~~sh
python3 -m venv .venv
.venv/bin/pip install fonttools brotli
.venv/bin/python build.py InterVariable.ttf InterVariable-Italic.ttf
~~~

Skript yangi va eski alifbo harflari shriftda borligini tekshiradi, birortasi yetishmasa to‘xtaydi.
