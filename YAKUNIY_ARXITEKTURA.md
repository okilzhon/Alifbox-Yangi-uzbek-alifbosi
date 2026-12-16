# AlifboX — yakuniy arxitektura taklifi

2026-12-15 · 1.2 · Amalga oshirish uchun tavsiya · Hali sinovdan o‘tmagan

Asoslar — [loyiha talablari](ALIFBOX_PROJECT.md), [Codex taklifi](TAKLIF_CODEX.md), [Claude Code taklifi](TAKLIF_CLAUDE_CODE.md). Dastlabki takliflar qarorlar tarixini saqlaydi. Ular o‘zaro farq qilgan joylarda quyidagi tanlovlar tavsiya etiladi.

## 1. Asosiy qaror

**Bitta Rust yadrosi barcha platformalar uchun matnni o‘giradi.** Brauzer uni WebAssembly orqali, kelajakdagi klaviaturalar mahalliy adapter orqali chaqiradi. TypeScript SDK yuklash, kirishni tekshirish va natijani dasturchiga qaytarish uchun javob beradi. Bir xil kirish, profil, himoyalangan oraliqlar va qoidalar versiyasi barcha muhitda bir xil natija berishi kerak.

Birinchi reliz — avvalgi va yangi lotin o‘rtasida ikki yo‘nalishli, oflayn ishlaydigan web konvertor va sinovdan o‘tgan SDK. Foydalanuvchi asl matnni natija bilan taqqoslaydi, noaniq joylarni ko‘radi va istasa natijani nusxalaydi. Asl nusxa alohida saqlanadi, chunki teskari konvertatsiya ayrim belgilarni tiklay olmaydi.

Server, hisob, telemetriya va masofaviy konvertatsiya kerak emas. Kirill, lug‘at, tilni aniqlash, AI, hujjat formatlari, kengaytma va klaviaturalar keyingi relizlarga qoladi.

## 2. Ikki taklifning qiyosi

| Mezon | Codex hissasi | Claude Code hissasi | Yakuniy tanlov |
|---|---|---|---|
| Imlo va Unicode · 30% | Asl bo‘laklarni saqlash, ikkala matndagi indekslar | Teskari tekshiruv, yashirin belgilar va aralash yozuv | Himoya va xavf tekshiruvi almashtirishdan oldin bajariladi. Teskari natija qayta tekshiriladi |
| Maxfiylik · 25% | Tarmoq, saqlash, xatolar va maxfiy maydonlar sinovlari | Yadroni cheklash, CSP, brauzer profili sinovi | Har qatlamda cheklov va uni tekshiruvchi sinov |
| Platformalar · 20% | Umumiy yadro va alohida adapterlar | UTF-16 yordamchisini qayta ishlatish, klaviatura sinovi | Umumiy indeks moduli va so‘z tugaganda yakuniy qaror |
| Sinash va xizmat · 15% | Mustaqil kutilgan natijalar, kichik PR lar | JSONL, belgilangan oraliqlar, tasdiq holati | Til qoidalari va texnik invariantlar alohida tekshiriladi |
| Tezlik va hajm · 10% | Teng funksiyali prototiplar, adapter xarajatini o‘lchash | Dastlabki budjetlar | Ikkala yo‘nalish alohida o‘lchanadi. Qisman prototipdan umumiy xulosa olinmaydi |

Besh mezon bo‘yicha amaliy natijalar hali yo‘q. Shu sabab raqamli reyting ochiq qoladi. O‘lchovdan keyin har mezonga 1–5 ball berilib, vazniga ko‘paytiriladi. Maxfiy matn sizib chiqishi relizni to‘xtatadi.

### Bahsli texnik tanlovlar

- **WASM uchun dastlab wasm-bindgen.** Claude Code qo‘lda yozilgan C ABI ni taklif qilgan. Natijada matndan tashqari o‘zgaruvchan uzunlikdagi ogohlantirishlar va oraliqlar ham bor. Birinchi versiyada bufer egaligi, ajratish va bo‘shatishni qo‘lda boshqarish xavfini kamaytiramiz. Kutubxona va qurish vositasi versiyalarini birga mahkamlaymiz. Qo‘lda ABI faqat o‘lchovda bog‘lovchi qatlam muammo bo‘lsa va alohida xotira auditi bilan ko‘rib chiqiladi.
- **Rust yadrosida no_std + alloc va forbid(unsafe_code).** Bog‘liqliklarni minimal tutamiz. Unicode aniqligiga kerak bo‘lsa tekshirilgan kutubxonaga ruxsat beramiz. no_std yakka o‘zi tarmoqni taqiqlamaydi. CI bog‘liqliklar, faol xususiyatlar va WASM importlarini tekshiradi.
- **Indekslar uchun core/ ichida alohida modul.** Dvigatel UTF-8 baytlar bilan ishlaydi. UTF-16 ishlatuvchi adapterlar bitta yordamchi moduldan foydalanadi. Brauzerga oid yuklash va xatolar yadroga kirmaydi.
- **Yakuniy so‘z bo‘yicha qaror.** Masalan, `shahaр` oxiridagi `р` kirill harfi. Agar dastlabki `sh` darhol almashtirilsa, aralash so‘zni saqlash qoidasi buziladi. Kelajakdagi klaviatura tahrirlanayotgan so‘zni vaqtincha ko‘rsatadi va yakunlashda umumiy dvigatelni chaqiradi. Xavfsiz tahrirlash imkoni bo‘lmasa avtomatik rejim o‘chadi.

## 3. Modullar va ma’lumot oqimi

~~~text
apps/web → packages/sdk → packages/wasm → core
platforms/* → packages/ffi → core                 (keyin)
apps/browser-extension → packages/sdk             (keyin)
tests/corpus → Rust, Node va brauzer sinovlari
~~~

| Modul | Vazifasi |
|---|---|
| core/ | Profil va qoidalar versiyasi, himoya, so‘z chegaralari, registr, almashtirish, teskari tekshiruv, ogohlantirishlar, indeks yordamchisi |
| packages/wasm/ | Rust turlarini tashqi interfeysga moslash, oraliqlarni umumiy modul orqali o‘girish |
| packages/sdk/ | ESM, TypeScript turlari, modulni bir marta yuklash, UTF-16 kirishini tekshirish, xatolar |
| apps/web/ | Ikki matn maydoni, yo‘nalish, asl nusxani tiklash, ogohlantirishlar, oflayn resurslar |
| tests/corpus/ | Dvigateldan mustaqil kutilgan natijalar va manbalar |
| docs/ va .github/ | Qarorlar, qoidalar, tekshirish tartibi, CI va reliz dalillari |

Keyinchalik dictionaries/ va language-detector/ himoya qilinadigan oraliqlarni taklif qiladi. Foydalanuvchi belgilagan himoya ustun. Mahalliy adapterlar uchun FFI vositasi birinchi platforma tajribasida tanlanadi. SDK va UI da alifbo qoidalari takrorlanmaydi.

## 4. Konvertatsiya shartnomasi

Profillar — `uz-Latn-1995` va `uz-Latn-2026`. Bular ichki identifikatorlar. [Loyiha hujjatining 2-bo‘limi](ALIFBOX_PROJECT.md) alifbo manbasini ko‘rsatadi.

**Qonun matnidan tekshirilgan faktlar** ([O‘RQ-1184, lex.uz](https://www.lex.uz/uz/acts/8548754), 2026-12-15 da o‘qilgan):

- Qonun 21.10.2026 da rasmiy e’lon qilingan. 4-moddaga ko‘ra olti oydan keyin, ya’ni taxminan 2027-yil 21-aprelda kuchga kiradi.
- Harf shakllari qonunda rasm bilan berilgan. Sahifa matnida yangi harflar quyidagi kod nuqtalarida: Ö U+00D6, Ğ U+011E, Ş U+015E (vergul emas, cedilla), Ç U+00C7 va ularning kichik shakllari. Tutuq U+02BC.
- LOOKALIKE_LETTER qoidasi shu kod nuqtalariga tayanadi. Ular PR 1 qoidalar hujjatida qayd etiladi va reliz oldidan qayta tekshiriladi.

Quyidagi avtomatik qarorlar loyiha qoidalari sifatida sinovdan o‘tkaziladi.

1. Profil juftligi, matn va himoya oraliqlarini tekshirish. Xatoda qisman natija qaytmaydi.
2. Foydalanuvchi oraliqlari, http(s), www manzillari, e-pochta va @nomlarni ajratish. Kesishgan oraliqlarni birlashtirish. Himoya ichida almashtirish va ogohlantirish yo‘q. Hech bir moslik chegara ustidan o‘tmaydi.
3. Asl matnda so‘z, registr, tirnoq va qo‘shma belgilarni tahlil qilish. Aralash yozuvli so‘zni to‘liq saqlash. O/G va keyingi harf orasida U+0060 yoki U+00B4 bo‘lsa ham butun so‘zni saqlash (acute misoli). Boshqa xavfli birikmalarda faqat tegishli bo‘lakni saqlash.
4. Eng uzun moslikni tanlash. Oʻ/Gʻ/Sh/Ch ↔ Ö/Ğ/Ş/Ç va kichik shakllar. Teskari yo‘nalishda Ö, Ğ, Ş, Ç ning ajratilgan diakritikali shakllari ham taniladi. Faqat tanilgan nomzodlar solishtirish uchun normallashtiriladi. Qolgan matn, bo‘shliq, CRLF va tutuq aynan saqlanadi.
5. Asl va natija oraliqlarini parallel hisoblash. Mos kelgan bo‘lak shu o‘tishda qayta ishlanmaydi.
6. Faqat teskari yo‘nalishda natijani oldinga bir marta o‘girish. Natijaga ko‘chirilgan himoya oraliqlari va bir xil tirnoq kontekstidan foydalanish. Tekshiruv ichida qayta tekshiruv chaqirilmaydi. Tanilgan harflarning kanonik teng shakllari farq hisoblanmaydi. Haqiqiy farq bo‘lsa tegishli so‘zga ROUNDTRIP_MISMATCH qo‘shiladi. Matn avtomatik tuzatilmaydi.

**Chegara.** Qayta tekshiruv ba’zi yo‘qotishlarni topadi. U muallifning niyatini yoki xorijiy so‘zni aniqlay olmaydi. Masalan, himoyalanmagan `ship` → `şip`. Web ilova bu cheklovni ko‘rsatadi.

**Tirnoq qoidasi.** [PR 1 qoidalari](docs/rules-uz-latn.md) bo‘yicha so‘z ichidagi apostrof tirnoqni yopmaydi. So‘z oxirida ochiq tirnoqqa mos yopuvchi belgi O yoki G dan keyin ham tirnoq holatini yopadi. Bu holatda belgi saqlanadi va APOSTROPHE_AMBIGUOUS qaytadi. Keyingi so‘zga ochiq tirnoq holati o‘tmaydi.

Masalan, `'tog' va tog'` → `'tog' va toğ`. Faqat birinchi g dan keyingi belgi ogohlantirish oladi. Tirnoqli misollar til ko‘rigigacha proposed holatida qoladi.

### Bahsli holatlar uchun boshlang‘ich qarorlar

| Kirish | Natija | Sabab yoki ogohlantirish |
|---|---|---|
| `G'isht`, `tog'` | `Ğişt`, `toğ` | U+02BB, U+2018, U+2019, U+0027 taniladi. Teskari natijada U+02BB |
| `'tog'` | Aslicha | APOSTROPHE_AMBIGUOUS, yopuvchi tirnoq bo‘lishi mumkin |
| `Oʼzbek` | Aslicha | TUTUQ_AFTER_OG, U+02BC saqlanadi |
| O/G dan keyin U+0060 yoki U+00B4 | Aslicha | APOSTROPHE_AMBIGUOUS, avtomatik qabul qilish til ko‘rigiga qoladi |
| `ŞAHAR`, `Şahar`, `Ş.` | `SHAHAR`, `Shahar`, `Sh.` | Yakka Ş uchun CASE_AMBIGUOUS. Ç ham shu tartibda |
| `sH`, `cH` | Aslicha | MIXED_CASE |
| `Ishoq` → avvalgi | `Ishoq` | Oldinga tekshirishda `Işoq` chiqadi. ROUNDTRIP_MISMATCH, tutuq qo‘shilmaydi |
| `Șahar`, `CH4`, `сhoy` | Aslicha | Mos ravishda LOOKALIKE_LETTER, CODE_LIKE, MIXED_SCRIPT |
| s + U+200B + h yoki Ş + U+0301 | Aslicha | HIDDEN_CHAR yoki EXTRA_MARK |

Ushbu jadval sinov uchun boshlang‘ich kutilmalarni beradi. Til bo‘yicha tasdiq olinmaguncha bahsli misollar proposed holatida turadi. Qoidaga ta’sir qiluvchi o‘zgarishlar rulesVersion va o‘zgarishlar jurnalida qayd etiladi.

## 5. SDK va web interfeysi

| Chaqiruv yoki tur | Shartnoma |
|---|---|
| `createConverter({ wasm? }?) → Promise<Converter>` | Standart manba paketdagi WASM. Mahalliy URL, baytlar yoki tayyor modul berish mumkin. Yashirin CDN yo‘q |
| `convert(text, { from, to, protectedRanges? }) → Result` | Yuklangandan so‘ng sinxron. Har chaqiruv mustaqil |
| `Result` | `{ text, warnings, rulesVersion }` |
| `Warning` | `{ code, sourceRange, outputRange }`. Manba boshi, oxiri va kod bo‘yicha tartiblanadi |
| `AlifboxError` | UNSUPPORTED_PAIR, INVALID_RANGE, INVALID_TEXT yoki INIT_FAILED. Faqat kod va zarur indeks, matn yo‘q |

SDK oraliqlari UTF-16 birliklarida, boshlanish kiradi va oxiri kirmaydi. Juftsiz surrogatlar kodlashdan oldin tekshiriladi. Butun son bo‘lmagan, manfiy, teskari, chegaradan tashqari yoki surrogat juftini bo‘luvchi indekslar rad etiladi. Bo‘sh oraliqlar tashlab yuboriladi.

**Nazorat misoli.** `🙂sh sH` → `🙂ş sH`. MIXED_CASE manbada [5,7), natijada [4,6). Birinchi sh himoyalansa ikkala oraliq [5,7) bo‘ladi.

Web ilovada faqat eng so‘nggi so‘rov natijasi ko‘rsatiladi. Yo‘nalishni almashtirish, tozalash va yangi tahrir eski so‘rovni bekor qiladi. Ogohlantirish tanlanganda ikkala maydonda tegishli bo‘lak ko‘rsatiladi. Aslini tiklash amali xotiradagi nusxadan foydalanadi. Yuklash xatosida matn qoladi va mahalliy qayta urinish taklif qilinadi.

## 6. Maxfiylik va reliz talablari

| Qatlam | Qaror | Qabul sinovi |
|---|---|---|
| Yadro | Kiritish-chiqarish va matn jurnali yo‘q. Vositalar versiyalari mahkamlanadi | no_std qurilishi, bog‘liqlik va importlar ro‘yxati tekshiriladi |
| Web | Statik resurslar, tashqi skript va analitika yo‘q. Oddiy matn chiqariladi. CSP: `script-src 'self' 'wasm-unsafe-eval'`, `connect-src` faqat WASM faylining manzili. `'wasm-unsafe-eval'` bo‘lmasa WASM ishga tushmaydi. Service Worker skripti alohida CSP bilan beriladi, unda `connect-src` faqat keshlanadigan resurslar ro‘yxati | Uchinchi tomon so‘rovi bloklanadi. HTML va skript namunalari bajarilmaydi. WASM shu CSP ostida yuklanadi |
| Matn | Faqat tezkor xotirada. URL, jurnal, brauzer ombori va keshga yozilmaydi. Imlo tekshiruvi, avtomatik to‘ldirish va tarjima o‘chiriladi | Sun’iy noyob satr bilan so‘rovlar, omborlar va toza profil tekshiriladi. Nusxalash faqat foydalanuvchi buyrug‘ida |
| Oflayn | Service Worker faqat ro‘yxatdagi versiyalangan resurslarni keshlaydi. JS va WASM birga yangilanadi | Birinchi yuklashdan keyin internet uziladi, brauzer qayta ochiladi. Uzilgan yangilanishda oldingi to‘liq versiya ishlaydi |
| Kelajakdagi adapterlar | Matnni o‘qishdan oldin maydon turi tekshiriladi. Parol, PIN va noma’lum maydonda avtomatik rejim o‘chadi. Global tugma jurnali yo‘q. Android IME manifestida `INTERNET` ruxsati yo‘q, iOS klaviaturasida `RequestsOpenAccess = NO`: tarmoqni OS to‘sadi. Windows TSF va Linux da bunday OS taqiqi yo‘q, u yerda kod va bog‘liqlik auditi kerak | Matn o‘qish va yadro chaqiruvi soni nol. Har platformada ruxsatlar va qurilma sinovi. Android manifesti va iOS Info.plist CI da tekshiriladi |

Ilova tayyor bo‘lgach, konvertatsiya tarmoq so‘rovi chiqarmasligi kerak. Resurs yangilanishi alohida tekshiriladi. Profilni tekshirish diagnostika vazifasini bajaradi. Brauzer, kengaytma, tizim buferi yoki SDK ni ulagan boshqa sayt ustidan to‘liq nazorat va’da qilinmaydi. Ommaviy relizdan oldin /privacy sahifasida shu chegaralar va hosting jurnallari tushuntiriladi.

## 7. Dalillar va o‘lchovlar

**Korpus.** tests/corpus/ ichida har JSONL satrida id, source, status, from, to, input, expected va warnings bo‘ladi. Himoya oraliqlari ixtiyoriy. Oddiy misollardagi ⟦…⟧ belgilari indekslarni mustaqil test yordamchisida hisoblashga xizmat qiladi. U dvigatelning indeks modulini chaqirmaydi. Oraliqlar kesishganda yoki belgilar matnning o‘zida uchraganda markers=false va aniq oraliqlar beriladi. Qo‘lda tekshirilgan emoji misoli yordamchining o‘zini ham tekshiradi.

- **confirmed** — tasdiqlangan misol. Xato CI ni to‘xtatadi. Imlo bo‘yicha tasdiqni til mutaxassisi beradi.
- **proposed** — natija hisobotda ko‘rinadi. Ochiq imlo masalalari reliz oldidan ko‘rib chiqiladi.
- **rejected** — rad etish sababi bilan tarixda qoladi.
- **Majburiy texnik sinovlar** tasdiq holatiga bog‘liq emas. Noto‘g‘ri kirishlar, himoyalangan baytlar, indekslar, bo‘sh matn, CRLF, emoji va bir qiymatli misollarning qaytishi tekshiriladi. Bo‘sh korpus muvaffaqiyat deb hisoblanmaydi.

Rust, Node va uch brauzer dvigatelida natija, kodlar va teng birlikka o‘girilgan oraliqlar solishtiriladi. Tasodifiy Unicode sinovlari va muntazam fuzz sinovlari qo‘shiladi. Web bosqichida klaviatura boshqaruvi, ekran o‘quvchi, oflayn va maxfiylik tekshiruvlari o‘tkaziladi.

**Dastlabki maqsadlar, hali o‘lchanmagan.** SDK JS + WASM gzip hajmi 50 KiB gacha, bo‘sh keshda birinchi natija 300 ms gacha, 100 KiB uchun p95 16 ms, 1 MiB uchun p95 250 ms. Qurilma va tarmoq sharoitlari hisobotda yoziladi. UI sezilarli band bo‘lsa Worker bilan takroriy sinov qilinadi.

Rust + WASM va tajriba TypeScript versiyasi past quvvatli telefon hamda noutbukda sinaladi. 1 KiB, 100 KiB va 1 MiB matnlar, har yo‘nalish uchun 5 qizdirish va 50 o‘lchov. Mediana, p95, adapter xarajati, xotira va sovuq yuklanish alohida qayd etiladi. Faqat bir xil natijali funksiyalar taqqoslanadi. Mahalliy adapterlar rejasi uzoqqa surilsa va WASM budjetga sig‘masa, TypeScript yo‘li qayta baholanadi. Mahsulotda bitta dvigatel qoladi.

## 8. Amalga oshirish ketma-ketligi

| Bosqich | Ish | Tugallanish mezoni |
|---|---|---|
| PR 1 · Qoidalar va korpus | Profil jadvali (qonun matnidagi kod nuqtalari bilan), tirnoq qoidasi, ogohlantirishlar ustuvorligi, JSONL sxemasi, loyiha misollari va 4-bo‘limdagi chegaraviy holatlar | Takroriy id, yetishmayotgan manba va noto‘g‘ri markerlar aniqlanadi. Tasdiqlangan hamda bahsli misollar ajratilgan |
| PR 2 · Rust | Ikkala yo‘nalish, himoya, indeks moduli, qayta tekshiruv va xossa sinovlari | Majburiy sinovlar va confirmed korpus o‘tadi. no_std qurilishi hamda bog‘liqliklar tekshiriladi |
| PR 3 · WASM va SDK | Bog‘lovchi qatlam, ESM, turlar, 6-bo‘limdagi CSP li sahifa | Rust, Node, Chromium, Firefox va WebKit natijalari mos. Xato holatlari hamda konvertatsiya paytidagi tarmoq sinovi o‘tadi. `'wasm-unsafe-eval'` ni qo‘llaydigan eng past brauzer versiyalari qayd etilgan, eskisida INIT_FAILED |
| Web va ommaviy reliz | Tezlik tajribasi, to‘liq UI, oflayn kesh, maxfiylik sahifasi, integratsiya misollari | Qurilma sinovlari va audit natijalari qayd etilgan. Nom, litsenziya va ochiq imlo qarorlari ko‘rib chiqilgan |

Keyingi bosqichda avval bitta mahalliy klaviatura adapteri sinaladi. Yakunlangan matn umumiy konvertor natijasiga mos kelishi hamda maxfiy maydon himoyasi ishlashi ko‘rsatilgach, qolgan platformalar bo‘yicha qaror qabul qilinadi.
