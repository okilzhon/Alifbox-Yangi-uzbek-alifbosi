# AlifboX uchun arxitektura taklifi — Claude Code

2026-12-15 · Mustaqil taklif · [Loyiha talablari, 0.1](ALIFBOX_PROJECT.md) · [Codex taklifi](TAKLIF_CODEX.md)

## 1. Qaror

**Rust yadrosi (`#![no_std]`), brauzer uchun WebAssembly va kichik TypeScript SDK ni tavsiya qilaman.** Asosiy tanlovda Codex bilan bir xil xulosaga keldim. Farqim to‘rtta:

1. **Maxfiylik va’da bilan emas, platforma cheklovi bilan ta’minlanadi.** Yadroda kiritish-chiqarish API si umuman yo‘q, web sahifani CSP cheklaydi, mobil klaviaturada tarmoq ruxsati so‘ralmaydi.
2. **Teskari yo‘nalish natijasi avtomatik qayta tekshiriladi.** Yangi lotindagi `Ishoq` avvalgi lotinda «I-sh-oq» deb o‘qiladi. Bunday joylarni dastur o‘zi topadi.
3. **Oldinga yo‘nalish qoidalari klaviaturaga tayyor.** Qaror qabul qilish uchun ko‘pi bilan bitta keyingi belgi kerak bo‘ladi.
4. **Korpusdagi indekslar qo‘lda yozilmaydi.** Til mutaxassisi oraliqni belgi bilan ko‘rsatadi, UTF-8 va UTF-16 indekslarini test dasturi hisoblaydi.

Hujjatdagi tezlik, hajm va ishlab chiqish xarajati haqidagi raqamlar **taxmin yoki maqsad**. Prototip, qurilma sinovi va o‘lchov hali yo‘q.

### Qonun bo‘yicha tekshirilgan faktlar

Manba: [O‘RQ-1184, lex.uz](https://www.lex.uz/uz/acts/8548754), 2026-12-15 da sahifa matni o‘qildi.

- 1-modda: 28 harf va bitta tutuq belgisi. Ro‘yxatda `ng` harf sifatida yo‘q (24 asosiy harf + Ğ, Ö, Ş, Ç). Eski va yangi harflar orasidagi moslik jadvali qonunda yo‘q.
- Harf shakllari rasm bilan berilgan. Sahifa matnidagi kod nuqtalari: Ö U+00D6, Ğ U+011E, Ş U+015E (cedilla), Ç U+00C7 va ularning kichik shakllari. Tutuq U+02BC. Sahifaning o‘z matnida oʻ uchun U+02BB ishlatilgan.
- Rasmiy e’lon: 21.10.2026. 4-moddaga ko‘ra qonun e’lon kunidan olti oy o‘tgach kuchga kiradi. Hisob bo‘yicha bu taxminan 2027-yil 21-aprel. Sahifada «hali kuchga kirmagan» deb ko‘rsatilgan.
- Sahifada asl qonun 931-XII (1993) va uning 1995-yilgi nashri (Axborotnoma, 1995, №6, 119-modda) keltirilgan. `uz-Latn-1995` nomi shu tahrirga ishora qiladi.

## 2. Rust + WASM va TypeScript: baholash mezonlari bo‘yicha

| Mezon (vazn) | Rust + WASM + TS SDK | Faqat TypeScript | Dalil qanday olinadi |
|---|---|---|---|
| Imlo va Unicode (30%) | `&str` turi UTF-8 to‘g‘riligini kafolatlaydi. Registr jadvali locale ga bog‘liq emas | Satrda juftsiz surrogat bo‘lishi mumkin. `toLocaleUpperCase('tr')` `i` ni `İ` ga aylantiradi. Ikkalasida ham aniqlik korpusdan keladi, tildan emas | Bir xil korpus ikkala variantda |
| Maxfiylik (25%) | `no_std` yadroda tarmoq va fayl API si yo‘q, kod ularni chaqira olmaydi | Yadro cheklovi faqat lint va ko‘rib chiqish bilan | Qurilish tekshiruvi, tarmoq sinovi |
| Platformalararo (20%) | Bitta kutubxona: Windows TSF (C ABI), IBus/Fcitx5, Android IME, iOS kengaytmasi (UniFFI) | Har klaviaturaga JS dvigateli kerak yoki qoidalarni qayta yozish kerak | Keyingi bosqichda bitta platformada prototip |
| Sinash (15%) | Korpus Rust da tez ishlaydi, WASM natijasi u bilan solishtiriladi. Ikki vositalar to‘plami | Bitta vositalar to‘plami | CI vaqti, yangi qoida qo‘shish tajribasi |
| Tezlik va hajm (10%) | Ishga tushirish va matnni nusxalash xarajati bor. Uzun matnda yutishi mumkin (taxmin) | Ishga tushirish arzonroq (taxmin) | 7.3-banddagi o‘lchov |

**Qachon tanlovni o‘zgartiraman?** Klaviatura bosqichi rejadan chiqarilsa yoki bir yildan ko‘proqqa surilsa va Rust varianti 7.3-banddagi hajm yoki vaqt budjetiga past quvvatli telefonda sig‘masa, yadroni TypeScript da yozishni taklif qilaman. Korpus dvigatelga bog‘liq emas, shuning uchun bu qaror birinchi PR dan keyin ham arzon o‘zgaradi. Ikkita ishlab chiqarish dvigatelini parallel saqlamaymiz.

## 3. Modul chegaralari

Web ilova → TypeScript SDK → WASM qatlami → Rust yadrosi. Keyinchalik: klaviatura adapteri → FFI qatlami → shu yadro.

| Joy | Javobgarlik | Cheklov va uni nima majburlaydi |
|---|---|---|
| core/ | Profil, so‘zlarga bo‘lish, himoya, qoidalar, registr, ogohlantirish, UTF-8 → UTF-16 indeks yordamchisi | `#![no_std]` + `alloc`: tarmoq va fayl API si yo‘q. `#![forbid(unsafe_code)]`. Ishlash vaqtidagi bog‘liqlik 0, `cargo-deny` tekshiradi |
| tests/corpus/ | JSONL misollar, holati va manbasi bilan | Kutilgan natija dvigateldan olinmaydi. `confirmed` holatni faqat til mutaxassisi beradi (CODEOWNERS) |
| packages/wasm/ | Qo‘lda yozilgan C ABI: `alloc`, `free`, `convert` → bitta bufer | `unsafe` faqat shu yerda. Imlo qarori qabul qilmaydi |
| packages/sdk/ | ESM, turlar, modulni yuklash, matn va oraliqni tekshirish, buferni o‘qish, xato turlari | Harf almashtirmaydi. Tarmoqqa faqat WASM faylini yuklash uchun murojaat qiladi |
| apps/web/ | Ikki matn maydoni, yo‘nalish, noaniqliklar ro‘yxati, nusxalash, oflayn | Statik fayllar. Matn xotiradan boshqa joyga yozilmaydi (6-bo‘lim) |
| packages/ffi/ (keyin) | Swift/Kotlin uchun UniFFI, C++ uchun C sarlavhasi | Klaviatura bosqichida qo‘shiladi |
| dictionaries/, language-detector/ | Keyingi bosqich | Yadroga `protectedRanges` beradi, yadro o‘zgarmaydi |
| platforms/, apps/browser-extension/ | Faol maydon, ruxsat, qo‘llash va bekor qilish | 6-bo‘limdagi platforma cheklovlari |

**wasm-bindgen ishlatmayman.** API bitta funksiyadan iborat. Qo‘lda yozilgan ABI qisqa bo‘ladi (taxmin), crate va CLI versiyalarini moslashtirish shart emas. Xotira xatolari ko‘paysa wasm-bindgen ga o‘tish arzon.

**UTF-16 yordamchisi yadroda turadi.** JS, Windows, Android va iOS (NSRange) UTF-16 indeksini ishlatadi. Har adapter uni qayta yozmaydi.

**Birinchi relizga kirmaydi:** server, hisob, telemetriya, xato hisoboti, qoidalar uchun alohida til (DSL), o‘zgargan joylar ro‘yxati, kirill, lug‘at, til aniqlash. Qoidalar kodda yoziladi, spetsifikatsiya — korpus.

## 4. Matnni o‘girish qoidalari

### 4.1 Tartib

1. **Tekshirish.** Juftlik va oraliqlar noto‘g‘ri bo‘lsa xato qaytadi, qisman natija yo‘q.
2. **Himoya.** Foydalanuvchi oraliqlari, `http(s)://` va `www.` bilan boshlanuvchi URL, e-pochta, `@foydalanuvchi` birlashtiriladi. Moslik himoya chegarasini kesib o‘tmaydi. Oxiri `.uz`, `.com` kabi qisqa ro‘yxatdagi domen bo‘lgan manzillar — taklif, korpusda `proposed`.
3. **So‘zlar.** So‘z — harflar va so‘z ichidagi U+02BB, U+02BC hamda apostrofga o‘xshash belgilar ketma-ketligi.
4. **Almashtirish.** Har pozitsiyada eng uzun mos birikma tanlanadi. Natija shu chaqiruvda qayta o‘girilmaydi. Chiqishdagi harflar har doim tayyor (precomposed) shaklda: U+00D6, U+011E, U+015E, U+00C7 va kichiklari.
5. **Registr.** Faqat o‘z jadvalimiz bilan. `toLocaleUpperCase`, ICU locale funksiyalari ishlatilmaydi.
6. **Ogohlantirishlar** manbadagi tartibda, manba va natija oraliqlari bilan qaytadi.

**Oldinga (1995 → 2026).**

- O/G dan keyingi belgi: U+02BB har doim harf belgisi. U+2018, U+2019, U+0027, U+0060 (`` ` ``) va U+00B4 (´) so‘z ichida bo‘lsa (keyingi belgi harf) — harf belgisi. So‘z oxirida ham harf belgisi (`tog'` → `toğ`). Istisno: shu satrda so‘z boshida ochilgan bittalik tirnoq hali yopilmagan bo‘lsa, bo‘lak o‘zgarmaydi va `APOSTROPHE_AMBIGUOUS` qaytadi.
- O/G + U+02BC tutuq sifatida qoladi, lekin `TUTUQ_AFTER_OG` qaytadi. Bu belgi ba’zan oʻ o‘rnida yoziladi, jim o‘tkazib yuborish xato natijani to‘g‘ri ko‘rsatadi.
- `sh`/`Sh`/`SH` → `ş`/`Ş`/`Ş`, `ch` xuddi shunday. `sH`, `cH` saqlanadi, `MIXED_CASE`.
- Moslik o‘zgarmaydi va ogohlantirish qaytadi: birikma qismlari orasida ko‘rinmas belgi bo‘lsa (U+00AD, U+200B–U+200D, U+2060, U+FEFF) — `HIDDEN_CHAR`. Birikma raqamga yopishgan bo‘lsa (`CH4`) — `CODE_LIKE`. Oxirgi belgidan keyin qo‘shma diakritika kelsa — `EXTRA_MARK`.
- Bitta so‘zda lotin va kirill harflari aralashsa (`сhoy`, birinchi harf kirill) — o‘zgarishsiz, `MIXED_SCRIPT`.

**Klaviatura sharti.** Oldinga almashtirish qarori uchun ko‘pi bilan bitta keyingi belgi va «ochiq tirnoq bor» degan bitta holat kerak. Kutilayotgan matn ko‘pi bilan 2 belgi (`o'`). Ogohlantirishlar butun so‘zni ko‘rishi mumkin, almashtirish ko‘rmaydi. Teskari yo‘nalish so‘z registriga qaraydi, shuning uchun faqat butun matn uchun ishlaydi. Klaviatura bosqichida `Composer` qo‘shiladi va «belgilab kiritish = butun matnni o‘girish» xossa testi bilan tekshiriladi.

**Teskari (2026 → 1995).**

- Ö → Oʻ (U+02BB), Ğ → Gʻ, Ş → Sh/SH, Ç → Ch/CH. Ajratilgan shakl (O + U+0308, G + U+0306, S + U+0327, C + U+0327) ham taniladi. Qo‘shimcha diakritika bo‘lsa o‘zgarmaydi, `EXTRA_MARK`. To‘liq NFC kutubxonasi kerak emas: nomzodlar soni sakkizta.
- Registr: so‘zda boshqa registrli harf bo‘lsa va ularning hammasi bosh harf bo‘lsa — `SH`, aks holda — `Sh`. Bitta harfli so‘z uchun loyiha qoidasi: `Sh` va `CASE_AMBIGUOUS`.
- O‘xshash harflar (Ș ș U+0218/U+0219, Ǧ ǧ U+01E6/U+01E7) o‘zgarmaydi, `LOOKALIKE_LETTER`. Qonun matnida cedilla ishlatilgan.
- **Qayta tekshirish.** Natijadagi har bir so‘z yana oldinga o‘giriladi. Manbadagi so‘z bilan farq qilsa, `ROUNDTRIP_MISMATCH` qaytadi. U avvalgi lotinda boshqacha o‘qiladigan `s+h`, `c+h` va O/G + apostrof birikmalarini topadi. Teskari o‘girish vaqti taxminan ikki barobar oshadi (taxmin).

### 4.2 Qaytarib bo‘lmaydigan va bahsli holatlar

Barchasi taklif. Til mutaxassisi tasdiqlamaguncha korpusda `proposed` bo‘ladi.

| Kirish | Yo‘nalish | Natija | Kod | Sabab |
|---|---|---|---|---|
| `Oʼzbek` (O + U+02BC) | yangi | o‘zgarmaydi | TUTUQ_AFTER_OG | Tutuqmi yoki noto‘g‘ri yozilgan oʻ — dastur bilmaydi |
| `` o`zbek `` | yangi | `özbek` | — | So‘z ichida: harf belgisi |
| `katta tog'.` | yangi | `katta toğ.` | — | So‘z oxiri, ochiq tirnoq yo‘q |
| `'tog'` | yangi | o‘zgarmaydi | APOSTROPHE_AMBIGUOUS | Oxirgi belgi yopuvchi tirnoq bo‘lishi mumkin |
| `Ishoq` | avvalgi | `Ishoq` | ROUNDTRIP_MISMATCH | Avvalgi lotinda sh deb o‘qiladi. Tutuqni dastur o‘zi qo‘ymaydi |
| `Ş. MIRZIYOYEV` | avvalgi | `Sh. MIRZIYOYEV` | CASE_AMBIGUOUS | Taklif: qo‘shni so‘zlar to‘liq bosh harfli bo‘lsa `SH.`. Qonunning lex.uz dagi imzosida `SH. MIRZIYOYEV` yozilgan |
| `Șahar` (U+0218) | avvalgi | o‘zgarmaydi | LOOKALIKE_LETTER | Rumincha vergulli S |
| `CH4` | yangi | o‘zgarmaydi | CODE_LIKE | Kimyoviy formula |
| `s` + U+00AD + `hahar` | yangi | o‘zgarmaydi | HIDDEN_CHAR | Word/web dan nusxalangan yashirin bo‘g‘in chizig‘i |
| `сhoy` (kirill с) | yangi | o‘zgarmaydi | MIXED_SCRIPT | Bir so‘zda ikki yozuv |
| S + U+0327 + U+0301 | avvalgi | o‘zgarmaydi | EXTRA_MARK | Ortiqcha diakritika yo‘qolib qoladi |
| `O'Brien`, `ship` | yangi | `ÖBrien`, `şip` | — | Lug‘atsiz rejim cheklovi. Himoya yoki keyingi lug‘at hal qiladi |

## 5. SDK shartnomasi

Imzolar muhokama uchun, amalga oshirilmagan.

```ts
type Script = 'uz-Latn-1995' | 'uz-Latn-2026';

function createConverter(options?: {
  wasm?: URL | BufferSource | WebAssembly.Module; // standart: paketdagi fayl
}): Promise<Converter>;

interface Converter {
  convert(text: string, options: {
    from: Script; to: Script;
    protectedRanges?: Array<[start: number, end: number]>; // UTF-16, [start, end)
  }): ConvertResult; // sinxron
}

interface ConvertResult { text: string; warnings: Warning[]; rulesVersion: string }
interface Warning { code: WarningCode; source: [number, number]; output: [number, number] }

class AlifboxError extends Error {
  code: 'UNSUPPORTED_PAIR' | 'INVALID_RANGE' | 'INVALID_TEXT' | 'INIT_FAILED';
  index?: number; // faqat INVALID_TEXT: birinchi juftsiz surrogat o‘rni
}
```

- **Xatolar** `AlifboxError` sifatida tashlanadi. Xabarda matn bo‘lmaydi, faqat kod va indeks. Ogohlantirishlar xato emas, natijaning bir qismi.
- **Juftsiz surrogat.** `TextEncoder` uni jimgina U+FFFD ga almashtiradi (`"a\uD800b"` → `61 ef bf bd 62`, Node da tekshirildi). Shuning uchun SDK avval `isWellFormed()` bilan tekshiradi va `INVALID_TEXT` ni indeks bilan qaytaradi. Web ilova shu joyni belgilab ko‘rsatadi.
- **`wasm` parametri.** Baytlar yoki tayyor modul Node, brauzer kengaytmasi va `fetch` yopiq muhitlar uchun kerak. Yashirin CDN so‘rovi yo‘q. WASM yuklanmasa `INIT_FAILED`, serverga o‘tish yo‘q.
- **Oraliqlar.** SDK da UTF-16, yadroda UTF-8. Manfiy, teskari, matndan tashqari yoki surrogat juftini bo‘luvchi oraliq `INVALID_RANGE`. Ustma-ust oraliqlar birlashtiriladi. Indekslar faqat ogohlantirish chegaralari uchun, matn bo‘ylab bir marta o‘tib hisoblanadi.
- **Identifikatorlar** ichki nom. Ular BCP 47 sintaksisiga mos, lekin IANA da ro‘yxatdan o‘tmagan. Natija maydonida HTML uchun `lang="uz-Latn"` ishlatiladi.
- **Versiyalar.** SDK semver interfeysga tegishli, `rulesVersion` natijaga. Natijani o‘zgartirgan har bir tuzatish CHANGELOG da korpus misolining `id` si bilan yoziladi.
- Codex taklifidagi `🙂sh sH` indeks misolini qayta hisobladim. U to‘g‘ri va korpusga o‘zgarishsiz kiradi.

## 6. Maxfiylik: va’da emas, majburiy cheklov

| Qatlam | Cheklov | Qabul sinovi |
|---|---|---|
| core/ | `no_std`: tarmoq va fayl API si yo‘q. Bog‘liqlik 0 | CI `no_std` qurilishi, `cargo-deny` |
| Web sahifa | HTTP sarlavhasida CSP: `default-src 'none'; script-src 'self' 'wasm-unsafe-eval'; connect-src <WASM faylining aniq manzili>; worker-src 'self'; style-src 'self'; img-src 'self'; manifest-src 'self'; form-action 'none'; base-uri 'none'; frame-ancestors 'none'; require-trusted-types-for 'script'` | Begona manzilga `fetch` CSP xatosi bilan to‘xtaydi |
| Matn maydonlari | `spellcheck="false"`, `autocomplete="off"`, `autocorrect="off"`, `autocapitalize="off"`, `translate="no"`. Chrome ning kengaytirilgan imlo tekshiruvi yoqilgan bo‘lsa matn Google serveriga yuboriladi. Firefox qayta yuklashda maydon qiymatini tiklashi mumkin | Profil papkasi sinovi (pastda) |
| Asl matn | Faqat JS o‘zgaruvchisida. `sessionStorage`, `localStorage`, IndexedDB va Cache Storage ga yozilmaydi. Matn URL ga qo‘shilmaydi | Omborlarda noyob sinov satri yo‘q |
| Hosting | Analitika, cookie, tashqi shrift va CDN yo‘q. Service Worker faqat ro‘yxatdagi fayllarni keshlaydi. Uning skripti alohida CSP bilan beriladi: `connect-src` faqat shu fayllar | Yuklangandan keyin tarmoq so‘rovi 0 |
| Brauzer kengaytmasi (keyin) | Faqat `activeTab` va `scripting`, `host_permissions` yo‘q. Forma, tahrirlanadigan maydon, script, style, code va pre o‘tkazib yuboriladi | Ruxsatlar ro‘yxati manifest da tekshiriladi |
| Android IME (keyin) | Manifestda `INTERNET` ruxsati yo‘q. Parol va PIN turidagi maydonda o‘chadi | OS tarmoqni bloklaydi |
| iOS klaviatura (keyin) | `RequestsOpenAccess = NO`: tizim tarmoqni bermaydi. Maxfiy maydonda tizim o‘z klaviaturasini qo‘yadi | Qurilmada tekshiriladi |
| macOS, Windows, Linux (keyin) | macOS: tarmoq ruxsatisiz sandbox (tekshiriladi). Windows TSF ilova jarayoniga yuklanadi, Linux da ham OS taqiqi yo‘q: kod auditi, InputScope va content purpose. Maydon turi noma’lum bo‘lsa avtomatik rejim o‘chadi | Platforma bo‘yicha sinov jadvali |

**CSP ochiq qoldiradigan yo‘l.** `location = ...` orqali boshqa sahifaga o‘tish CSP bilan to‘silmaydi. Bunga qarshi uchinchi tomon kodi yo‘q, Trusted Types va kod ko‘rib chiqiladi. `'wasm-unsafe-eval'` ni qo‘llamaydigan eski brauzerlarda `INIT_FAILED` chiqadi. Eng past versiyalar 3-PR da jadvalga yoziladi.

**Ta’minot zanjiri.** Lockfile, `npm ci --ignore-scripts`, `rust-toolchain.toml`, `cargo-deny`. Har relizda WASM fayli xeshi e’lon qilinadi va manba koddan qayta qurib tekshiriladi (maqsad).

**Huquqiy.** `/privacy` sahifasi bo‘ladi: matn yig‘ilmaydi, hosting jurnallarida IP qancha saqlanadi. Hosting tanlanganda O‘RQ-547 ning 27¹-moddasi shartlari tekshiriladi.

**Qabul sinovlari** (Playwright: Chromium, Firefox, WebKit):

1. Sahifa va Service Worker yuklanadi. Noyob satr ikkala yo‘nalishda o‘giriladi, yo‘nalish almashtiriladi, natija nusxalanadi. Shundan keyin tarmoq so‘rovi 0. Brauzer omborlarida bu satr yo‘q.
2. **Profil papkasi sinovi.** Toza profil bilan brauzer ochiladi, satr yoziladi, brauzer yopiladi. Profil papkasida satr UTF-8 va UTF-16LE da qidiriladi, natija 0. Bu sessiyani tiklash, formani tiklash va imlo keshini qamraydi.
3. HTML va skript namunalari aynan matn bo‘lib qoladi. Chromium da Trusted Types `innerHTML` ga yozishni bloklaydi.
4. Tez yozish va yo‘nalishni almashtirishda faqat oxirgi so‘rov natijasi ko‘rsatiladi (Codex taklifidagi tartib raqami).

## 7. Sinov va o‘lchash rejasi

### 7.1 Korpus formati

Bir qatorda bitta misol, JSONL:

```json
{"id":"case-001","from":"uz-Latn-1995","to":"uz-Latn-2026","input":"🙂sh ⟦sH⟧","expected":"🙂ş ⟦sH⟧","warnings":["MIXED_CASE"],"status":"confirmed","source":"TAKLIF_CODEX.md, 5-bo‘lim"}
```

- `⟦…⟧` (U+27E6/U+27E7) ogohlantirish oralig‘ini ko‘rsatadi. N-chi juftlik N-chi ogohlantirishga tegishli. Test dasturi belgilarni olib tashlaydi va Rust hamda SDK uchun indeksni o‘zi hisoblaydi. Matnda shu belgilar kerak bo‘lsa, misolga `"markers": false` qo‘shiladi.
- `status`: `confirmed` — CI ni to‘xtatadi. `proposed` — ishlaydi, natija hisobotga chiqadi, CI ni to‘xtatmaydi. `rejected` — sababi bilan saqlanadi, qayta qo‘shilmasligi uchun.
- Har bir misolda manba bor: loyiha hujjati, til mutaxassisi, topilgan xato.

### 7.2 Sinov qatlamlari

| Qatlam | Nima tekshiriladi | Vosita | CI ni to‘xtatadimi |
|---|---|---|---|
| Korpus | Natija, ogohlantirish kodi, ikkala kodlashdagi oraliqlar | Rust test; SDK Node va 3 brauzerda | Ha (`confirmed`) |
| Xossalar | Oldinga o‘girish takrorlansa natija o‘zgarmaydi. Himoyalangan baytlar aynan saqlanadi. Oraliqlar chegarada, tartibli, belgi o‘rtasidan bo‘linmaydi. Bir qiymatli matn ikki tomonlama o‘girilsa asliga qaytadi | proptest | Ha |
| Fuzz | Ixtiyoriy UTF-8 da yadro to‘xtamaydi. SDK ixtiyoriy UTF-16 da natija yoki `AlifboxError` qaytaradi, U+FFFD hosil qilmaydi | cargo-fuzz, JS fuzz | Kunlik |
| Mutatsiya | Korpus qoida o‘zgarishini sezadimi. Tirik qolgan mutant — korpusdagi bo‘shliq | cargo-mutants | Yo‘q, hisobot |
| Web | Klaviatura bilan boshqarish, ekran o‘quvchi yorliqlari, mobil va desktop, internetsiz qayta ochish, 6-bo‘lim sinovlari | Playwright, axe | Ha |

Unicode jadvallari Rust versiyasiga bog‘liq, shuning uchun toolchain `rust-toolchain.toml` da qotiriladi. Versiya yangilansa korpus to‘liq qayta ishlatiladi.

### 7.3 Budjetlar va o‘lchov

Quyidagilar **maqsad**, o‘lchov emas:

| Ko‘rsatkich | Maqsad |
|---|---|
| JS + WASM, gzip | ≤ 50 KiB |
| Kesh bo‘sh, past quvvatli Android telefonda birinchi natijagacha | ≤ 300 ms |
| 100 KiB matn, p95 | ≤ 16 ms (bitta kadr) |
| 1 MiB matn, p95 | ≤ 250 ms. Oshsa, web ilova Worker ishlatadi |

O‘lchash usuli Codex taklifining 7-bo‘limidagidek: qurilma, brauzer, paket versiyasi va qurish rejimi qayd etiladi, 5 qizdirishdan keyin 50 chaqiruv mediana va p95. Loyiha talabidagi TypeScript bilan solishtirish uchun yadro tayyor bo‘lgach, faqat oldinga yo‘nalishli kichik TS prototipi yoziladi. U shu korpus va budjetlar bilan o‘lchanadi va asosiy kodga qo‘shilmaydi.

## 8. Dastlabki uchta kichik PR

| PR | O‘zgarish | Qabul sharti |
|---|---|---|
| 1. Qoidalar va korpus | `docs/adr/0001-engine.md` (tanlov va rad etilgan variant), `docs/rules-uz-latn.md` (profillar, belgilar jadvali, ogohlantirish kodlari), `tests/corpus/*.jsonl`, format tavsifi, CODEOWNERS. Kod yo‘q | Loyiha hujjatining 3-bo‘limidagi barcha misollar va 4.2-banddagi holatlar bor. Har misolda `status` va `source`. `confirmed` misollarni til mutaxassisi tasdiqlagan. CI da JSONL tahlil qilinadi |
| 2. Rust yadrosi | core/: ikkala yo‘nalish, himoya, registr, ogohlantirishlar, qayta tekshirish, UTF-16 yordamchisi. Korpus test dasturi, proptest, fuzz nishoni. CI: fmt, clippy, test, cargo-deny | Barcha `confirmed` misollar o‘tadi. Ishlash vaqtidagi bog‘liqlik 0. `no_std` qurilishi o‘tadi |
| 3. WASM va SDK | packages/wasm (C ABI), packages/sdk (ESM, turlar), CSP li bitta sinov sahifasi | SDK natijasi korpusda Rust bilan baytma-bayt bir xil (3 brauzer + Node). Emoji, `INVALID_RANGE`, `INVALID_TEXT`, `INIT_FAILED` sinovdan o‘tadi. Yuklangandan keyin tarmoq so‘rovi 0 |

Keyin: TS tajribasi (7.3), web ilova interfeysi, `/privacy`. Ommaviy npm relizi web sinovlaridan keyin.

## 9. Codex taklifi bilan solishtirish

**Bir xil fikrdamiz:** Rust + WASM + TS SDK, ikkita dvigatelni parallel saqlamaslik, birinchi relizda server va hisob yo‘qligi, UTF-8 va UTF-16 oraliqlari, korpus dvigateldan mustaqilligi, WASM yuklanmasa serverga o‘tmaslik, eski javob yangisini bosmasligi.

| Mavzu | Codex | Claude Code | Nega muhim |
|---|---|---|---|
| Teskari yo‘nalish | Natijani qayta tekshirish yo‘q | Har so‘z qayta o‘girilib tekshiriladi (`Ishoq`, `Michigan`) | Xato natija to‘g‘ri ko‘rinishining asosiy manbai |
| Apostrof | Juft tirnoq ko‘rinsa saqlash, aniq qoida til mutaxassisiga qoldirilgan | So‘z ichi / so‘z oxiri qoidasi, U+0060 va U+00B4, O/G + U+02BC uchun ogohlantirish | Qoidani testga aylantirish mumkin |
| Boshqa xavfli kirishlar | Aralash yozuv testlarda bor, ogohlantirish yo‘q | O‘xshash harflar, yashirin belgilar, aralash yozuv, `CH4` | Jim xatolarni ko‘rinadigan qiladi |
| Klaviatura | «Mahalliy interfeys orqali chaqirish mumkin» | Oldinga qoidalar 1 belgi oldinga qaraydi, `Composer` xossa testi | Kelajakdagi adapterlar uchun qoidalarni qayta yozish kerak bo‘lmaydi |
| Maxfiylikni majburlash | Sinov va jarayon | `no_std`, CSP, `INTERNET` ruxsati yo‘q, `RequestsOpenAccess = NO`, `spellcheck="false"`, profil papkasi sinovi | Bog‘liqlik buzilsa ham OS va brauzer to‘sadi |
| UTF-16 xaritasi | packages/wasm | core/ | Windows, Android, iOS ham UTF-16 ishlatadi |
| Korpus indekslari | JSON ichida yoziladi | Belgilar, indeksni dastur hisoblaydi | Qo‘lda hisoblash xatosi yo‘qoladi |
| WASM bog‘lovchisi | Ko‘rsatilmagan | Qo‘lda yozilgan C ABI | Bog‘liqlik va versiya muammosi kamayadi |

**Codex matnida aniqlashtirish kerak bo‘lgan joylar:**

- 4-bo‘lim, 5-band: «kirish nusxasini faqat joriy sessiya xotirasida saqlaydi». Bu `sessionStorage` emas, faqat JS o‘zgaruvchisi bo‘lishi kerak. `sessionStorage` qayta yuklashdan keyin ham saqlanadi va sessiyani tiklashda diskka tushishi mumkin.
- 5-bo‘lim: juftsiz surrogat uchun `INVALID_TEXT` to‘g‘ri. Lekin uni `TextEncoder` dan oldin tekshirish kerak, aks holda matn jimgina buziladi.
- 6-bo‘limda brauzerning o‘z xizmatlari (imlo tekshiruvi, formani tiklash) orqali sizib chiqish ko‘rsatilmagan.

**Baholash.** Ikkala taklif muallifi o‘zini baholamasligi kerak. Codex 9-bo‘limidagi shkala adolatli. Uni egasi yoki mustaqil ko‘rib chiquvchi 2- va 3-PR dalillari asosida to‘ldiradi. 1-PR (qoidalar va korpus) ikkala taklifda bir xil ehtiyoj. Uni qaysi taklif tanlanishidan qat’i nazar hozir boshlash mumkin.

## 10. Egasi va til mutaxassisi uchun savollar

1. O/G + U+02BC: faqat ogohlantirishmi yoki oʻ/gʻ deb o‘girish kerakmi?
2. Bitta harfli Ş qo‘shni so‘zlar to‘liq bosh harfli bo‘lsa `SH` bo‘ladimi?
3. U+0060 va U+00B4 oʻ belgisi sifatida qabul qilinadimi?
4. Ș (vergulli) o‘zgarishsiz qoladimi yoki Ş deb taniladimi?
5. `ROUNDTRIP_MISMATCH` da tutuqni (`Isʼhoq`) dastur taklif qilsinmi yoki faqat ogohlantirsinmi?
6. Hosting qayerda bo‘ladi va `/privacy` matnini kim tasdiqlaydi?
