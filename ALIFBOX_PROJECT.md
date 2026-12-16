# AlifboX — Bir til. Barcha platformalar.

2026-12-15 · Loyiha hujjati 0.1 · Arxitektura muhokamasi

**Maqsad** — foydalanuvchi o‘zbekcha matnni turli yozuvlar orasida qurilmaning o‘zida o‘gira olishi va dasturchilar ayni qoidalarni o‘z mahsulotiga ulashi.

AlifboX ishchi nom. Domen, GitHub tashkiloti, npm nomi va savdo belgisi tekshirilmagan. Rust va paket interfeysi muhokama uchun taklif. Litsenziya MIT, egasi 2026-12-16 da tasdiqlagan. Hozir faqat loyiha tuzilmasi va hujjatlar mavjud.

## 1. Birinchi foydalanuvchi va natija

Muharrir eski lotindagi maqolani brauzerga joylaydi, yo‘nalishni tanlaydi, natijani asl nusxa bilan yonma-yon tekshiradi va nusxalaydi. Yo‘nalish almashtirilganda matn yo‘qolmasin. Noaniq joylarni klaviatura bilan ko‘rib chiqish mumkin bo‘lsin. Matn sahifa yopilgandan keyin saqlanmasin.

Birinchi relizga ikki tomonlama lotin konvertori, umumiy sinovlar, oflayn ishlaydigan web ilova va mahalliy SDK kiradi. Tizim klaviaturasi, kirill, AI va fayl formatlari keyingi bosqichlar uchun ajratiladi.

## 2. Alifbo va manbalar

[O‘RQ-1184, 2026-yil 21-oktabr, Lex.uz](https://www.lex.uz/uz/acts/8548754)ning 1-moddasida 28 harf va bitta tutuq belgisi berilgan. 4-moddaga ko‘ra qonun rasmiy e’lon qilingan kundan olti oy o‘tgach kuchga kiradi. 2026-yil 15-dekabrda bu muddat hali tugamagan. Interfeysda «Avvalgi lotin» va «Yangi lotin (2026)» nomlarini ishlatish taklif etiladi. Reliz oldidan qonun holati va imlo qoidalarini qayta tekshirish kerak.

Quyidagi mosliklar dastur uchun taklif. Qonundagi jadval barcha kontekstlarda avtomatik almashtirish tartibini belgilamaydi.

| Avvalgi lotin | Yangi lotin | Teskari natija |
|---|---|---|
| Oʻ / oʻ | Ö / ö | Oʻ / oʻ |
| Gʻ / gʻ | Ğ / ğ | Gʻ / gʻ |
| Sh / sh | Ş / ş | Sh / sh |
| Ch / ch | Ç / ç | Ch / ch |
| ng | ng | ng |
| ʼ (tutuq) | ʼ | ʼ |

### Matnni qayta ishlash

1. Manba va maqsad yozuvini foydalanuvchi belgilaydi. Aralash matnni avtomatik aniqlash birinchi versiyaga kirmaydi.
2. URL, e-pochta va foydalanuvchi himoyalagan oraliqlarni dastlab ajratish. Ularni baytma-bayt saqlash. Keyinchalik shaxsiy lug‘at umumiy lug‘atdan ustun bo‘ladi.
3. O va G dan keyin U+02BB, U+2018, U+2019, U+0027 variantlarini tanish. U+02BC tutuqni alohida saqlash. Qo‘shtirnoq bilan chalkash holatlarni belgilash. Teskari natijada U+02BB ishlatish.
4. Unicode tarkibiy belgilarini moslashtirishda faqat nomzod bo‘laklarni NFC shaklida solishtirish. Qolgan matn, bo‘shliq va satr oxirlarini saqlash.
5. Bosh harflarni so‘zga qarab tiklash. SHAHAR → ŞAHAR → SHAHAR, Shahar → Şahar → Shahar. Yakka Ş uchun Sh tanlanadi va noaniqlik qaytariladi. Aralash registrli sH saqlanadi.
6. Apostrof turi va registr haqidagi ma’lumot yo‘qolishi mumkin. To‘liq qaytarish talab etilganda asl matnni saqlash imkonini foydalanuvchiga berish.

## 3. Tekshiriladigan misollar

| Kirish | Yo‘nalish | Kutilgan natija |
|---|---|---|
| O‘zbekiston uchun zamonaviy dasturiy yechimlar yaratish. | yangi | Özbekiston uçun zamonaviy dasturiy yeçimlar yaratiş. |
| G'isht va cho‘l | yangi | Ğişt va çöl |
| OʻĞIL | yangi | ÖĞIL |
| maʼno, Isʼhoq, tong | yangi | maʼno, Isʼhoq, tong |
| ÇOY, Şahar | avvalgi | CHOY, Shahar |
| Özbekiston uçun | avvalgi | Oʻzbekiston uchun |
| https://example.org/shahar | yangi | https://example.org/shahar |

Lug‘atsiz rejimda inglizcha ship ham şip bo‘lishi mumkin. Bu cheklovni foydalanuvchiga ko‘rsatish. Har bir topilgan xato uchun regressiya misolini qo‘shish.

## 4. Arxitektura taklifi

| Joy | Mas’uliyat |
|---|---|
| core/ | Rust kutubxonasi, yozuv profillari, registr, istisnolar va ogohlantirishlar. Tarmoq va UI ga bog‘lanmaydi |
| dictionaries/ | Versiyalangan lug‘at, manba, litsenziya va sinov misollari |
| language-detector/ | Keyinchalik xorijiy so‘zlarni mahalliy aniqlash |
| packages/wasm/ | Rust va brauzer orasidagi bog‘lovchi qatlam |
| packages/sdk/ | TypeScript turlari, ESM va oddiy HTML uchun mahalliy API |
| apps/web/ | Matn maydonlari, taqqoslash, nusxalash, oflayn kesh |
| apps/browser-extension/ | Tanlangan sahifa matnini ruxsat bilan o‘girish va aslini tiklash |
| platforms/ | Operatsion tizimga xos matn kiritish adapterlari |
| tests/ | Barcha adapterlar uchun yagona kirish va natija juftliklari |
| docs/ va .github/ | Qarorlar tarixi, hissa qo‘shish tartibi va CI |

**SDK loyihasi** — modul yuklangach convert(text, options) chaqiruvi text, warnings va rulesVersion qaytaradi. options ichida from, to va protectedRanges bo‘ladi. Yozuv identifikatorlari uz-Latn-1995 va uz-Latn-2026 ichki nomlardir. Rust ichida UTF-8 bayt, JavaScript chegarasida UTF-16 birliklari ishlatiladi. Oraliq boshi kiradi, oxiri kirmaydi. Noto‘g‘ri chegaralarni xato sifatida qaytarish. Ogohlantirishda manba oralig‘i va sabab kodi bo‘ladi.

React, Next.js, Vue va HTML misollari bitta SDK ni chaqiradi. Katta matn uchun Web Worker sinovdan o‘tkaziladi. Rust + WASM va TypeScript variantlarini bir xil korpusda yuklanish vaqti, paket hajmi, xotira va platformalararo xizmat xarajati bo‘yicha solishtirish kerak.

## 5. Maxfiylik va xavfsizlik

- Konvertatsiya lokal bajariladi. Matn, tugmalar, bufer va lug‘at telemetriya yoki xato jurnaliga yozilmaydi. Nusxalash faqat foydalanuvchi harakati bilan.
- Web ilova resurslarni birinchi yuklashda keshlaydi. Matn keshga kirmaydi. Oflayn sinov brauzer yopilib qayta ochilganda ham o‘tishi kerak.
- Kengaytma dastlab faqat faol sahifada foydalanuvchi buyrug‘i bilan ishlaydi. Forma, tahrirlanadigan maydon, script, style, code va pre o‘tkazib yuboriladi.
- Klaviatura adapteri faqat faol tahrir kontekstida ishlaydi. Parol, PIN, maxfiy yoki turi noma’lum maydonda o‘chadi. Global tugma yozuvi taqiqlanadi. Xavfsiz kontekstni ajrata olmaydigan platformada avtomatik rejim chiqarilmaydi.
- AI uchun avval lokal model baholanadi. Masofaviy xizmat alohida maxfiylik qarorini talab qiladi.

## 6. Bosqichlar va yakun mezonlari

1. **Poydevor.** Nom, litsenziya, alifbo profillari va arxitektura qarorini tasdiqlash. GitHub egasi va ko‘rinishini belgilash.
2. **Dvigatel.** Jadval misollari, bo‘sh satr, emoji, ajratilgan diakritika, CRLF, himoyalangan matn va takroriy konvertatsiya testlari o‘tadi.
3. **Web.** Mobil va desktop ko‘rinish, klaviatura boshqaruvi, ekran o‘quvchi, oflayn rejim va matn tarmoqqa chiqmasligi tekshiriladi.
4. **SDK.** Rust va WASM natijalari umumiy korpusda mos keladi. To‘rt integratsiya misoli toza muhitda ishlaydi.
5. **Desktop.** Windows 10/11 x64 va ARM64, macOS Intel va Apple Silicon, Ubuntu, Debian, Fedora uchun IBus/Fcitx integratsiyalari alohida tekshiriladi. Har bir kombinatsiya bo‘yicha sinov holati e’lon qilinadi.
6. **Brauzer.** Chrome, Edge va Firefox da dinamik sahifa, asl matnni tiklash va ruxsatlar tekshiriladi. Safari keyin baholanadi.
7. **Ommaviy reliz.** CI, xavfsizlik auditi, bog‘liqlik litsenziyalari, o‘rnatish va ortga qaytish yo‘riqnomasi tayyor bo‘ladi.
8. **Kengaytirish.** Android va iOS klaviaturalari, kirill ↔ lotin, imlo tekshirish, shaxsiy lug‘at, TXT/MD/DOCX, SEO va qidiruv. Har birida alohida sinov korpusi kerak.

## 7. Ochiq kod va boshqaruv

Mustaqil implementatsiya rejalangan. YangiAlifbo yoki boshqa loyihadan kod olinsa, avval aniq versiya va litsenziya tekshiriladi. MIT kodi uchun mualliflik va ruxsat matni saqlanadi. Lug‘atlar uchun foydalanish huquqi alohida qayd etiladi. SDK va qoidalar versiyasi alohida yuritiladi. Natijani o‘zgartiradigan har bir tuzatish CHANGELOG.md da misol bilan ko‘rsatiladi.

## 8. Codex va Claude Code uchun bir xil topshiriq

Ushbu hujjat asosida kod yozmasdan mustaqil arxitektura taklifini tayyorlang. Rust + WASM va TypeScript yo‘llarini solishtiring. Modul chegaralari, SDK imzosi, qaytarib bo‘lmaydigan holatlar, maxfiylik xavflari, sinov rejasi va dastlabki uchta kichik PR mazmunini bering. O‘lchanmagan natijalarni taxmin deb belgilang.

| Baholash mezoni | Vazn |
|---|---:|
| Imlo va Unicode aniqligi | 30% |
| Maxfiylik va xavfsizlik | 25% |
| Platformalararo qayta foydalanish | 20% |
| Sinash va xizmat ko‘rsatish qulayligi | 15% |
| Tezlik, hajm va xotira | 10% |

Har mezon 1–5 ball bilan dalil asosida baholanadi. Maxfiy matnni himoya qila olmaydigan taklif qayta ko‘rib chiqiladi. Yakuniy tanlov va rad etilgan variantlar sababi docs/ ichida qayd etilgach dasturlash boshlanadi.
