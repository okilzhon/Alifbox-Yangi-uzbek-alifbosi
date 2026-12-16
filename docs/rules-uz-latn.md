# AlifboX lotin profillari · PR 1

[Arxitektura 1.2](../YAKUNIY_ARXITEKTURA.md) · [Sinov to‘plami](../tests/README.md)

1995 va 2026 quyida uz-Latn-1995 va uz-Latn-2026 ichki profillarini bildiradi. Yangi shakllar uchun [alifbo jadvali](https://www.lex.uz/uz/acts/8548754) asos qilib olingan. Konvertatsiya va ogohlantirishlar loyiha taklifidir.

| 1995 | 2026 | Katta va kichik kod nuqtalari | Ajratilgan shakl |
|---|---|---|---|
| Oʻ oʻ | Ö ö | U+00D6 U+00F6 | O/o + U+0308 |
| Gʻ gʻ | Ğ ğ | U+011E U+011F | G/g + U+0306 |
| Sh sh | Ş ş | U+015E U+015F | S/s + U+0327 |
| Ch ch | Ç ç | U+00C7 U+00E7 | C/c + U+0327 |

1995 → 2026 da SH va CH ham bosh harf beradi. 2026 → 1995 da Ş yoki Ç yonidagi shu so‘zning boshqa registrli harflari mavjud va barchasi bosh bo‘lsa SH yoki CH yoziladi. Aks holda Sh yoki Ch, boshqa registrli harf bo‘lmasa CASE_AMBIGUOUS ham qaytadi. Ajratilgan shakllar teskari yo‘nalishda taniladi. Teskari natijada O/G belgisi U+02BB. Tutuq U+02BC va ng saqlanadi.

## Tirnoq holati · 1995 → 2026

Har satr boshida holat bo‘sh. CR, LF va CRLF holatni tozalaydi. Ichma-ich bittalik tirnoqlar birinchi versiyada talqin qilinmaydi. Harf deganda Unicode Letter toifasi tushuniladi, ammo U+02BB va U+02BC alohida belgilar sifatida ajratiladi. O va G qoidalari kichik shakllarga ham tegishli.

1. Holat bo‘sh, oldingi belgi satr boshi, bo‘shliq yoki ochuvchi qavs, keyingi belgi harf bo‘lsa, U+0027, U+2018 yoki U+0060 ochuvchi tirnoq bo‘ladi. Kutilgan yopuvchi mos ravishda U+0027, U+2019 yoki U+0060.
2. O/G dan keyin U+02BB har doim harfga tegishli. U+02BC saqlanadi va TUTUQ_AFTER_OG qaytadi. Ikkalasi ham holatni o‘zgartirmaydi.
3. So‘z oxiri deb keyin bo‘shliq, tinish belgisi yoki satr oxiri kelishini olamiz. Shu joyda kutilgan yopuvchi belgi uchrasa, uni saqlab **holatni darhol tozalash** kerak. Oldidan O/G kelgan bo‘lsa, faqat yopuvchi belgiga APOSTROPHE_AMBIGUOUS beriladi. Belgini qayta ishlash shu yerda tugaydi.
4. Qolgan O/G + U+0027, U+2018, U+2019 birikmalari keyin harf kelsa yoki so‘z oxirida tirnoq ochiq bo‘lmasa o‘giriladi. So‘z ichidagi apostrof ochiq tirnoqni yopmaydi.
5. O/G dan keyingi mos kelmagan bahsli apostrof, U+0060 yoki U+00B4 saqlanadi va APOSTROPHE_AMBIGUOUS oladi. U+0060 yoki U+00B4 O/G va keyingi harf orasida kelsa, butun so‘z saqlanadi. Masalan, `g´isht` o‘zgarmaydi, faqat ´ belgisi ogohlantirish oladi. Bu PR 1 dagi `acute` misoliga tayangan vaqtinchalik qaror. Mos kelmagan belgi ochiq holatni o‘zgartirmaydi.

Masalan, `'tog' va tog'` satrida birinchi belgi tirnoqni ochadi. 4-indeksdagi apostrof tirnoqni yopadi va [4,5) oralig‘ida ogohlantirish oladi. Oxirgi apostrof g bilan birga ğ ga aylanadi. `'G'isht' va tog'` ichida esa G dan keyingi apostrof so‘z ichida, shuning uchun tirnoq t dan keyin yopiladi.

## Ustuvorlik va oraliqlar

1. Himoyalangan oraliqlar, URL, e-pochta va @nomlarda ogohlantirish ham, almashtirish ham yo‘q. Boshidagi `“ „ ‘ ’ '` tirnoq manzilga kirmaydi. `http://`, `https://` yoki `www.` bilan boshlangan havola keyingi bo‘shliqqacha davom etadi, ichidagi qavs, vergul va nuqtali vergul ham himoyalanadi. Oxiridagi `. , ; : ! ?`, tirnoq va yopuvchi qavs havolaga kirmaydi. Ichki belgilar tirnoq holatiga ta’sir qilmaydi, satr chegarasi bundan mustasno. Moslik himoya chegarasidan o‘tmaydi.
2. Lotin va kirill aralash so‘z uchun butun so‘zga bitta MIXED_SCRIPT beriladi. So‘z harflar, ularga birikkan diakritikalar va ichki apostroflarni qamraydi. Raqamga tutash sh/ch kabi birikma uchun CODE_LIKE butun harf-raqam ketma-ketligini saqlaydi.
3. Bir xil bo‘lakda bir nechta xavf bo‘lsa birinchi mos kod qoladi. HIDDEN_CHAR (birikma orasida U+00AD, U+200B–U+200D, U+2060 yoki U+FEFF), EXTRA_MARK (ortiqcha diakritika), LOOKALIKE_LETTER (Ș/ș yoki Ǧ/ǧ), TUTUQ_AFTER_OG, APOSTROPHE_AMBIGUOUS, MIXED_CASE (sH yoki cH). Dastlabki ikkitasi butun nomzodni, o‘xshash harf va apostrof kodlari faqat bahsli belgini, MIXED_CASE juftlikni belgilaydi. Tirnoq holati ogohlantirishlarni saralashdan oldin yangilanadi.
4. Qolgan bo‘laklarda eng uzun moslik olinadi. CASE_AMBIGUOUS manba harfi va natija juftligini belgilaydi. Teskari natijani bir marta oldinga tekshirishda kanonik teng shakllar hisobga olinadi. Farq bo‘lsa ROUNDTRIP_MISMATCH butun so‘z uchun qo‘shimcha qaytadi. Himoyalangan bo‘laklar tekshiruvdan chiqariladi.
5. Ogohlantirishlar manba boshi, oxiri, kod tartibida chiqariladi. Natija indekslarini alohida hisoblash kerak. Tegilmagan matn va satr oxirlari aynan saqlanadi.
