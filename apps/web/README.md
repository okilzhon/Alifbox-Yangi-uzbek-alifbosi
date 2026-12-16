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

Dist papkasi ichidagi barcha fayllarni birgalikda HTTPS saytga joylang. JS uchun text/javascript, WASM uchun application/wasm MIME turlarini va server.mjs dagi CSP siyosatini saqlang. Oddiy file:// manzilida Service Worker ishlamaydi. Build jarayoni JS va WASM fayllarini o‘z ichiga olgan versiyalangan kesh ro‘yxatini yaratadi. Yangi versiya barcha resurslarni olgandan va avvalgi tablar yopilgandan so‘ng faollashadi.
