# AlifboX Web

Statik interfeys, modul shaklidagi Web Worker va mahalliy TypeScript SDK. Konvertatsiya qoidalari Rust yadrosida qoladi. Ilova matnni yubormaydi. Birinchi muvaffaqiyatli yuklashda Service Worker ilova resurslarini keshlaydi.

## Ishga tushirish

AlifboX ildizidan, [SDK vositalarini o‘rnatgandan](../../packages/sdk/README.md) so‘ng quyidagi buyruqlarni bajaring. Tayyor SDK mavjud bo‘lsa birinchi buyruqni o‘tkazib yuborish mumkin.

~~~sh
npm --prefix packages/sdk run build
npm --prefix apps/web run build
npm --prefix apps/web start
~~~

[Konvertorni ochish](http://127.0.0.1:4173/). PORT muhit o‘zgaruvchisi bilan portni almashtirish mumkin. Oflayn kesh aynan shu manzil, port va brauzer profiliga bog‘liq. «Oflayn tayyor» chiqishini kuting. Shundan so‘ng ilovani shu manzilda oflayn qayta ochish mumkin. Sayt ma’lumotlari o‘chirilsa birinchi yuklashni takrorlang.

## Foydalanish

- Namuna matnini o‘zingizniki bilan almashtiring. Natija avtomatik yangilanadi.
- Strelkalar natijani kirishga ko‘chiradi va yo‘nalishni o‘zgartiradi. «Tiklash» asl matnni qaytaradi. Yangi tahrir boshlansa eski nusxa bekor qilinadi.
- Ogohlantirishni tanlang. Asl matndagi tegishli bo‘lak tanlanadi, natijada u rang bilan belgilanadi.
- Natijani nusxalang yoki UTF-8 TXT faylini yuklab oling. Sahifa yopilganda dastur matn tarixini saqlamaydi.

## Sinov va tarqatish

PR 1 testlari va SDK uchun Playwright brauzerlari o‘rnatilgach, loyiha ildizida:

~~~sh
npm --prefix apps/web test
~~~

Testlar Chromium, Firefox va WebKit’da korpus, matn maydonlari, besh ekran kengligi, yo‘nalish, tiklash, katta matn, ogohlantirishlar va server to‘xtagach yangi tabda ishlashni tekshiradi. Chromium sinovi nusxalash va TXT yuklashni ham tekshiradi. Bu haqiqiy telefonlardagi sinovlar o‘rnini bosmaydi.

Dist papkasi ichidagi barcha fayllarni birgalikda HTTPS saytga joylang. JS uchun text/javascript, WASM uchun application/wasm MIME turlarini saqlang. Server sarlavha bera olsa, server.mjs dagi CSP siyosatini ham bering. GitHub Pages haqida pastda. Oddiy file:// manzilida Service Worker ishlamaydi. Build jarayoni JS va WASM fayllarini o‘z ichiga olgan versiyalangan kesh ro‘yxatini yaratadi. Yangi versiya barcha resurslarni olgandan va avvalgi tablar yopilgandan so‘ng faollashadi.

## GitHub Pages

Manzil: <https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/>. `.github/workflows/pages.yml` faqat qo‘lda ishga tushadi: Actions → Pages → Run workflow. U SDK va saytni yig‘adi, saytni Chromium’da Pages kabi sinaydi: `/<repo>/` yo‘lida, CSP sarlavhasisiz. Sinov o‘tsagina sayt joylanadi. Birinchi ishga tushirishdan oldin repo sozlamalarida Pages manbasini «GitHub Actions» qiling.

Shu sharoitni mahalliy tekshirish, loyiha ildizida:

~~~sh
PAGES_BASE=/Alifbox-Yangi-uzbek-alifbosi/ npm --prefix apps/web test
PAGES_BASE=/Alifbox-Yangi-uzbek-alifbosi/ npm --prefix apps/web start
~~~

Barcha havolalar nisbiy, shuning uchun sayt istalgan papkada ishlaydi. Service Worker doirasi va manifestdagi `start_url` sayt papkasining o‘zi.

### Pages’dagi CSP

GitHub Pages javob sarlavhalarini sozlashga ruxsat bermaydi. Sahifani faqat `index.html` dagi `<meta http-equiv="Content-Security-Policy">` himoya qiladi:

~~~text
default-src 'none'; base-uri 'none'; form-action 'none'; script-src 'self'; style-src 'self'; img-src 'self'; manifest-src 'self'; worker-src 'self'; connect-src 'none'
~~~

Sahifaning o‘zi tarmoqqa ulanmaydi va WASM ishga tushirmaydi. Buni worker qiladi. CSP 3 bo‘yicha sahifa siyosati worker’ga o‘tmaydi. `PAGES_BASE` testi buni Chromium, Firefox va WebKit’da tasdiqlaydi. Shuning uchun meta’da `connect-src 'none'` bor, `'wasm-unsafe-eval'` esa yo‘q. WASM sahifaning o‘zida ishga tushirilsa, test yiqiladi va meta’ni kengaytirish kerak bo‘ladi.

Faqat sarlavha bilan beriladigan himoyalar Pages’da yo‘q. `server.mjs` ularni beradi:

- `frame-ancestors 'none'`. Meta’da ishlamaydi, Pages `X-Frame-Options` ham yubormaydi. Boshqa sayt konvertorni iframe ichida ko‘rsata oladi (clickjacking). Xavf past: hisob, parol va to‘lov yo‘q, matn qurilmadan chiqmaydi.
- `worker.js` va `sw.js` uchun alohida CSP. Meta faqat sahifaga tegishli, worker va Service Worker CSP’siz ishlaydi. O‘rnini kod qoplaydi: SDK WASM’ni faqat shu origin’dan, yo‘naltirishsiz oladi. Service Worker faqat ro‘yxatdagi sayt fayllarini keshlaydi va beradi.
- `X-Content-Type-Options: nosniff`. Pages yubormaydi. Barcha fayllar loyihaniki, Pages MIME turini kengaytma bo‘yicha beradi.
- `sandbox`, `report-uri` va `report-to`. Meta’da ishlamaydi, loyiha ularni ishlatmaydi.

Boshqa farqlar:

- Pages `Cache-Control: max-age=600` yuboradi. Yangi versiya foydalanuvchiga 10 daqiqagacha kech yetishi mumkin. Service Worker keshni `cache: 'reload'` bilan to‘ldiradi, shuning uchun HTTP keshidagi eski fayl yangi versiyaga aralashmaydi.
- `okilzhon.github.io` origin’i egasining barcha Pages saytlari bilan umumiy, `'self'` ularning hammasini qamraydi. Ilova brauzerda matn saqlamaydi. Kesh nomlari sayt papkasi bilan ajratilgan.
- Pages `Access-Control-Allow-Origin: *` yuboradi. Boshqa saytlar fayllarni o‘qiy oladi, lekin ular baribir ochiq.
