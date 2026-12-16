# AlifboX uchun arxitektura taklifi — Codex

2026-12-15 · Mustaqil taklif · [Loyiha talablari, 0.1](ALIFBOX_PROJECT.md)

## 1. Qaror

**Rust yadrosi, brauzer uchun WebAssembly va TypeScript SDK ni tavsiya qilaman.** Bu tanlovning asosiy sababi kelajakdagi klaviatura adapterlari va brauzerda bir xil qoidalarni ishlatish imkoniyati. Birinchi relizda faqat avvalgi va yangi lotin o‘rtasidagi ikki yo‘nalishni chiqaramiz. Web ilova SDK ning birinchi iste’molchisi bo‘ladi.

Eng katta xavf — noto‘g‘ri o‘girilgan matnning foydalanuvchiga to‘g‘ri ko‘rinishi. Shu sabab dastlabki ishimiz har bir o‘zgarishning kutilgan natijasi va noaniq holatlarini yozib chiqish bo‘ladi. Yadro bilan birga mustaqil tekshirilgan misollar to‘plamini ham versiyalaymiz.

Bu hujjatdagi ishlash tezligi va ishlab chiqish xarajati haqidagi fikrlar taxmin. Prototiplar, qurilma sinovlari va o‘lchovlar hali yo‘q.

## 2. Ikki yo‘lni solishtirish

| Savol | Rust + WASM + TypeScript SDK | Faqat TypeScript |
|---|---|---|
| Birinchi web versiyani chiqarish | Rust va JS orasida matn, xato va indekslarni moslashtirish zarur | Bitta vositalar to‘plami bilan boshlash osonroq |
| Unicode aniqligi | UTF-8 chegaralari tekshiriladi, JS uchun indeks xaritasi kerak | JS va DOM indekslari mos, surrogat juftliklarini tekshirish kerak |
| Mahalliy klaviatura | Rust kutubxonasini mahalliy interfeys orqali chaqirish mumkin | JS muhitini ulash yoki qoidalarni boshqa tilda qayta yozish kerak bo‘lishi mumkin |
| Oflayn ishlash | WASM fayli va JS bir xil versiyada keshlanishi kerak | JS paketini keshlash yetarli |
| Tezlik | Uzun matnda yutishi mumkin, chegaradan o‘tishda nusxalash xarajati bor | Qisqa matnda ishga tushish xarajati kamroq bo‘lishi mumkin |
| Xizmat ko‘rsatish | Ikki til, ko‘proq CI vazifasi, yagona qoidalar kodi | Web jamoasi uchun sodda, mahalliy port paydo bo‘lsa natijalar farqlanishi mumkin |

**Qachon tanlovni o‘zgartiraman?** Agar birinchi ikki reliz faqat web uchun rejalashtirilsa va teng aniqlikdagi TypeScript prototipi past quvvatli qurilmada kelishilgan yuklanish talablarini bajarsa, Rust integratsiyasini kechiktirishni taklif qilaman. WASM maqsadli muhitda bloklansa ham shu qarorni qayta ko‘ramiz. Ikkita ishlab chiqarish dvigatelini parallel saqlamaymiz.

## 3. Modul chegaralari

Web ilova → TypeScript SDK → WASM adapteri → Rust yadrosi. Keyinchalik mahalliy dastur → platforma adapteri → shu Rust yadrosi. Yadro chaqiruvchi dastur haqida hech narsa bilmaydi.

| Joy | Javobgarlik | Cheklov |
|---|---|---|
| core/ | Profil, matnni bo‘laklash, himoyalangan oraliqlar, registr, almashtirish, ogohlantirish | Tarmoq, fayl tizimi, DOM va klaviaturaga murojaat qilmaydi |
| tests/ | UTF-8 JSON misollari, kutilgan matn, sabab kodlari va indekslar | Kutilgan natija dvigatelning o‘zidan olinmaydi |
| packages/wasm/ | Matn va oraliqlarni uzatish, UTF-8 ↔ UTF-16 chegaralarini hisoblash | Imlo qarori qabul qilmaydi |
| packages/sdk/ | Modulni yuklash, parametrlarni tekshirish, bir xil xato turlari | O‘zicha harf almashtirmaydi |
| apps/web/ | Asl va natija matni, ogohlantirishlar, nusxalash, oflayn resurslar | Matnni saqlamaydi va serverga jo‘natmaydi |
| dictionaries/ va language-detector/ | Keyingi bosqichda versiyalangan istisnolar va til bo‘yicha tavsiyalar | Birinchi reliz ularga bog‘lanmaydi |
| platforms/ va apps/browser-extension/ | Ruxsat, faol maydon, matnni qo‘llash va bekor qilish | Himoyalangan maydon matnini yadroga uzatmaydi |

Birinchi reliz uchun server, foydalanuvchi hisobi va ma’lumotlar bazasi kerak emas. Web ilova statik fayllardan tarqatiladi. SDK React, Next.js, Vue va oddiy HTML bilan ishlash uchun UI kutubxonasiga bog‘lanmaydi.

## 4. Matnni o‘girish tartibi

1. **Kirishni tekshirish.** Profil juftligi va himoyalangan oraliqlarni tekshiramiz. Xato bo‘lsa qisman natija qaytarmaymiz.
2. **Himoyalash.** Foydalanuvchi belgilagan oraliqlar, URL va e-pochta manzillarini birlashtiramiz. Bu bo‘laklar o‘zgarishsiz ko‘chadi. Moslik himoya chegarasidan o‘ta olmaydi.
3. **So‘z va registrni aniqlash.** Almashtirishdan avval butun so‘zni ko‘ramiz. Masalan, ŞAHAR va Şahar boshidagi bir xil harf turlicha ochiladi.
4. **Moslikni tanlash.** Har bir pozitsiyada eng uzun mos birikmani tanlaymiz. NFC shakli solishtirish uchun ishlatiladi. Mos kelmagan bo‘lakni asl satrdan ko‘chiramiz. Hosil bo‘lgan matnni shu chaqiruvda qayta o‘girmaymiz.
5. **Natijani yig‘ish.** Asl va natija indekslarini alohida yuritamiz. Ogohlantirishlar manbadagi tartibda qaytadi. Asl matnni tiklash uchun web ilova kirish nusxasini faqat joriy sessiya xotirasida saqlaydi.

### Qaytarib bo‘lmaydigan va bahsli holatlar

| Misol | Taklif qilingan natija | Sabab |
|---|---|---|
| G'isht → Ğişt → Gʻisht | Teskari yo‘nalishda U+02BB | Dastlabki apostrof turi yo‘qoladi |
| Ş → Sh | CASE_AMBIGUOUS | Yakka harfdan SH yoki Sh ekanini bilib bo‘lmaydi |
| sH → sH | MIXED_CASE | Noodatiy registrni foydalanuvchi hal qiladi |
| Isʼhoq → Isʼhoq | Tutuq saqlanadi | s va h yonma-yon kelmagan |
| O + U+0308 → Oʻ | Yangi lotindan avvalgi lotinga | Birikkan va ajratilgan diakritika teng taniladi |
| ship → şip | Himoyalansa ship qoladi | Avtomatik til aniqlash birinchi relizda yo‘q |

**Muhim chegara.** O yoki G dan keyin kelgan yopuvchi tirnoq harf belgisi bilan chalkashishi mumkin. Masalan, ‘O’ ichidagi oxirgi belgini avtomatik yutish matnni buzadi. Juft tirnoq aniq ko‘rinsa uni saqlashni, kontekst yetarli bo‘lmasa bo‘lakni o‘zgarishsiz qoldirib APOSTROPHE_AMBIGUOUS qaytarishni taklif qilaman. Bu istisno til mutaxassisi bilan tasdiqlanishi kerak.

## 5. SDK shartnomasi

Quyidagi imzolar muhokama uchun. Ular hali amalga oshirilmagan.

- `createConverter({ wasmUrl? }) → Promise<Converter>` modulni bir marta yuklaydi. Standart manzil paket bilan birga beriladi. Yashirin CDN so‘rovi bo‘lmaydi.
- `converter.convert(text, { from, to, protectedRanges? }) → Result` yuklangan modulda sinxron ishlaydi.
- `Result = { text, warnings, rulesVersion }`. Har bir ogohlantirishda `code`, `sourceRange` va `outputRange` bor. Matnning o‘zi ogohlantirishga qo‘shilmaydi.
- `from` va `to` uchun ichki identifikatorlar `uz-Latn-1995` va `uz-Latn-2026`. Bir xil yoki noma’lum juftlik uchun UNSUPPORTED_PAIR qaytadi.
- Oraliq `[start, end)` ko‘rinishida. SDK da UTF-16 birliklari, yadroda UTF-8 baytlari ishlatiladi. Manfiy, teskari, matndan tashqaridagi yoki Unicode belgisini bo‘luvchi oraliq INVALID_RANGE xatosini beradi. Juftsiz surrogat INVALID_TEXT bilan rad etiladi.
- WASM yuklanmasa INIT_FAILED qaytadi. Ilova kirish matnini saqlab qoladi va qayta urinishni taklif qiladi. Serverga avtomatik o‘tish yo‘q.

**Indeks sinovi.** `🙂sh Ş` satrida `sh` SDK uchun [2,4), Rust uchun [4,6). Bu oraliq himoyalansa `sh` saqlanadi. Himoyasiz `🙂sh sH` → `🙂ş sH` holatida esa sH ogohlantirishining manba oralig‘i [5,7), natija oralig‘i [4,6). Shu misol ikkala matn oynasida belgilashni tekshiradi.

SDK versiyasi interfeysga, rulesVersion natija qoidalariga tegishli. Qoidalar o‘zgarganda eski va yangi natijalar farqi misollar bilan e’lon qilinadi. Web kesh yangilanishida JS va WASM bir relizdan olinadi.

## 6. Maxfiylik va nosozliklar

| Xavf | Himoya | Qabul sinovi |
|---|---|---|
| Matn analitika yoki xato hisobotiga tushadi | Uchinchi tomon skriptlarisiz ishlash, matnsiz xato kodlari | Noyob sinov satrini so‘rovlar, jurnal va brauzer omborlarida qidirish |
| Kiritilgan HTML ishga tushadi | Matn maydoni va oddiy matn sifatida chiqarish | HTML va skript namunalari aynan matn bo‘lib qoladi |
| Eski hisoblash yangi natijani bosadi | Har so‘rovga tartib raqami, faqat so‘nggi javobni ko‘rsatish | Tez yozish va yo‘nalishni almashtirishda oxirgi matn yutadi |
| Parol yoki PIN o‘qiladi | Adapter matnni olishdan oldin maydon turini tekshiradi. Noma’lum holatda avtomatik rejim o‘chadi | Himoyalangan maydonda matn olish va yadro chaqiruvlari soni nol |
| Kengaytma sahifa tuzilishini buzadi | Faqat foydalanuvchi tanlagan matn tugunlari, o‘zgargan tugunni majburan tiklamaslik | Dinamik sahifada bekor qilish boshqa tahrirlarni saqlaydi |

Mahalliy SDK ni boshqa sayt ulaganda o‘sha sayt matnga kirishi mumkin. Maxfiylik kafolatini SDK bajaradigan amallar bilan chegaralaymiz. Begona saytning xatti-harakatiga kafolat bermaymiz.

## 7. Sinov va o‘lchash rejasi

**Majburiy tekshiruvlar**

- Asosiy hujjatdagi barcha misollarni ikkala yo‘nalishda tekshirish. Natija, ogohlantirish kodi va oraliqlar birgalikda solishtiriladi.
- Bo‘sh satr, CRLF, qo‘shma diakritika, emoji, apostrof variantlari, URL ichidagi sh, chegaradosh himoya oraliqlari va aralash yozuvni qamrash.
- Tasodifiy Unicode matnida yadro to‘xtab qolmasligi, himoyalangan bo‘laklar aynan saqlanishi va indekslar chegaradan chiqmasligini tekshirish.
- Faqat bir qiymatli, kanonik misollarda ikki tomonlama o‘girish asl matnni qaytarishi shart. Noaniq holatlar uchun alohida kutilgan natija yoziladi.
- Rust, WASM va SDK bir xil korpusdan o‘tadi. Brauzerni internet uzilgan holda qayta ochish, klaviatura orqali boshqarish va nusxalash alohida tekshiriladi.

**Tajriba.** Ikki kichik prototipda bir xil qoidalar, himoya va ogohlantirishlarni ishlatamiz. 1 KiB, 100 KiB va 1 MiB hajmdagi oddiy, aralash hamda ko‘p almashtirishli matnlarni olamiz. Kam quvvatli telefon va noutbukda qurilma, brauzer, paket versiyasi va qurish rejimini qayd etamiz.

Har variant uchun siqilgan JS + WASM hajmi, dastlabki yuklanishdan birinchi natijagacha vaqt, 5 ta qizdirishdan keyingi 50 chaqiruv medianasi va p95, mavjud bo‘lsa eng yuqori xotira sarfi yoziladi. Matnni adapterdan o‘tkazish ham vaqtga kiradi. Natijalari turlicha prototiplar tezlik bo‘yicha tenglashtirilmaydi. UI uzoq band bo‘lsa, Worker bilan o‘lchovni takrorlaymiz.

## 8. Dastlabki uchta kichik PR

| PR | O‘zgarish | Qabul sharti |
|---|---|---|
| 1. Qoidalar va korpus | docs/ ichida profil tavsifi, tests/ ichida JSON sxemasi va qo‘lda tekshirilgan misollar | Har ikki yo‘nalish, istisnolar, indekslar va muhokamali misollar ajratilgan. Tasdiqlanmagan holatlar majburiy testga kirmaydi |
| 2. Rust yadrosi | Ikki profil, himoya, registr, ogohlantirish va korpusni ishga tushiruvchi testlar | Tasdiqlangan misollar CI da o‘tadi. Yadroga tarmoq va UI bog‘liqligi kirmaydi |
| 3. WASM va minimal SDK | Modulni yuklash, convert interfeysi, indekslar va bitta HTML sinov sahifasi | Brauzer natijalari Rust bilan mos. Emoji, noto‘g‘ri oraliq va yuklanish xatosi sinovdan o‘tadi |

Uchinchi PR dagi SDK faqat web ilovani sinash uchun ichki versiya bo‘ladi. Ommaviy npm relizi web sinovlaridan keyin rejalashtiriladi. Keyingi alohida tajribada TypeScript prototipi bilan taqqoslab, tanlovni docs/ ichida qayd etamiz.

## 9. Claude Code taklifi bilan solishtirish varaqasi

Ikkala taklif uchun bir xil dalil talab qilinadi. 1 ball — talabga zid, 3 ball — amalga oshirish yo‘li va qabul sinovi aniq, 5 ball — talab takrorlanadigan sinov bilan tasdiqlangan. 2 va 4 oraliq baholar. Dalil yetishmasa katak ochiq qoladi.

| Mezon | Vazn | Qaysi dalil tekshiriladi | Codex | Claude Code |
|---|---:|---|---|---|
| Imlo va Unicode aniqligi | 30% | Korpus, noaniqlik va indeks sinovlari | — | — |
| Maxfiylik va xavfsizlik | 25% | Tarmoq, saqlash va maxfiy maydon sinovlari | — | — |
| Platformalararo qayta foydalanish | 20% | Brauzer va mahalliy muhitdagi umumiy qoidalar | — | — |
| Sinash va xizmat ko‘rsatish | 15% | Yangi qoidani qo‘shish va regressiyani topish jarayoni | — | — |
| Tezlik, hajm va xotira | 10% | Bir xil qurilma va korpusdagi o‘lchovlar | — | — |

Vaznli ball har bir bahoni uning foiz ulushiga ko‘paytirib, yig‘ish orqali 5 ballik shkalada hisoblanadi. Barcha mezonlar baholanmaguncha yakuniy reyting berilmaydi. Maxfiy matn himoyasi buzilsa, umumiy ball qancha bo‘lishidan qat’i nazar, taklif qayta ishlanadi.
