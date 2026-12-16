# AlifboX

O‘zbek yozuvini platformalararo o‘girish loyihasi. Rust yadrosi 0.1.0 ikkala lotin profili orasida matnni o‘giradi. Imlo misollari til mutaxassisi ko‘rigini kutmoqda.

> **Sinov bosqichi.** Imlo qoidalarini til mutaxassisi hali tasdiqlamagan. Klaviaturalar haqiqiy qurilmalarda sinalmagan. Windows, macOS va Linux paketlarida ishonchli raqamli imzo yo‘q, Android APK loyiha kaliti bilan imzolangan. Muhim matnlarda natijani o‘zingiz tekshiring.

[Asosiy loyiha hujjati va arxitektura topshirig‘i](ALIFBOX_PROJECT.md)

## Yuklab olish

O‘rnatmasdan, brauzerda: [AlifboX veb-konvertori](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/). Matn qurilmangizda qoladi. Birinchi ochilgandan so‘ng internetsiz ham ishlaydi ([tafsilotlar](apps/web/README.md)).

Android, Windows, macOS va Linux uchun tayyor paketlar va o‘rnatish yo‘riqnomasi: [v0.1.0-beta relizi](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/tag/v0.1.0-beta). Reliz raqami (`v0.1.0-beta`) butun loyihaga tegishli. Har bir paketning o‘z versiyasi bor: Android ilovasi 0.2.2, Linux paketlari va Rust yadrosi 0.1.0. Ular alohida yangilanadi.

## Rust yadrosi

[Qoidalar](docs/rules-uz-latn.md) · [Sinovlar](tests/README.md) · [API](core/src/lib.rs)

~~~rust
use alifbox_core::{convert, Profile::*};

let result = convert("O‘zbekiston uchun", Latin1995, Latin2026, &[]).unwrap();
assert_eq!(result.text, "Özbekiston uçun");
~~~

Himoya va ogohlantirish oraliqlari UTF-8 baytlarida beriladi. UTF-16 uchun indices::from_utf16 va indices::to_utf16 ishlatiladi. URL, @nom va e-pochta himoyasi oddiy matndagi shakllarni taniydi. Murakkab manzillar va chet tilidagi so‘zlarni aniq himoyalash uchun oraliqlarni bevosita bering.

Yangi muhitda Rustup, Node.js 22+ va npm talab qilinadi. Avval `npm ci --prefix tests --ignore-scripts`, so‘ng loyiha ildizida `sh tests/check-core.sh` ishlating. Skript barcha faol misollarni qat’iy tekshiradi. Oddiy CI da proposed misollar tafovuti hisobotga chiqadi, confirmed misollar tafovuti tekshiruvni to‘xtatadi.

## WebAssembly va TypeScript SDK

[SDK qo‘llanmasi](packages/sdk/README.md) · [TypeScript](packages/sdk/src/index.ts) · [WASM adapteri](packages/wasm/src/lib.rs)

Lokal paketni qurish uchun `npm --prefix packages/sdk run build`, Rust bilan qiyoslash uchun `npm --prefix packages/sdk test`, brauzerda ko‘rish uchun `npm --prefix packages/sdk run demo` buyrug‘ini ishlating.

## Web ilova

[Konvertor va oflayn ishlash bo‘yicha yo‘riqnoma](apps/web/README.md). Tayyor SDK bilan ishga tushirish uchun `npm --prefix apps/web run build` va `npm --prefix apps/web start`.

## macOS ilovasi

[AlifboX Desktop — foydalanish va sinovlar](platforms/macos/README.md). Swift/AppKit muharriri Rust yadrosini statik kutubxona orqali ishlatadi. Mac’da yig‘ish uchun `bash platforms/macos/build.sh test`.

## macOS klaviaturasi

[PR 6 · AlifboX Input Method](platforms/macos/InputMethod/README.md) — macOS matn maydonlarida so‘z tugashi bilan avtomatik konvertatsiya. PR 5 muharriridan mustaqil ishlaydi.

## Windows klaviaturasi

[PR 7 · Windows 10 va 11 uchun AlifboX](platforms/windows/README.md) — x64 va ARM64 uchun TSF xizmati. Mos matn maydonlarida bo‘sh joy bosilganda oxirgi so‘zni Latin1995 yozuvidan Latin2026 yozuviga o‘giradi. Windows qurilmasida tekshirish talab etiladi.

## Linux klaviaturasi

[PR 8 · IBus va Fcitx5 uchun AlifboX](platforms/linux/README.md). Faol matn maydonida so‘z vaqtincha ko‘rsatiladi. Space uni Latin2026 yozuvida, Escape esa asl shaklida kiritadi.

## Android klaviaturasi

[PR 9 · AlifboX Android IME](platforms/android/README.md) — tizim klaviaturasi, Rust va JNI, o‘zbekcha tezkor tugmalar va oflayn sinov maydoni. Android 7.0 yoki undan yangi versiya uchun mo‘ljallangan.

## iOS klaviaturasi

[PR 10 · AlifboX iOS](platforms/ios/README.md) — iPhone va iPad uchun tizim klaviaturasi, sozlash ilovasi va Swift orqali ulangan Rust yadrosi. Kengaytma to‘liq ruxsat so‘ramaydi.

## Litsenziya

[MIT](LICENSE). Kodni istalgan maqsadda ishlatish, o‘zgartirish va tarqatish mumkin. Litsenziya matni nusxalarda saqlanishi kerak.
