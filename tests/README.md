# AlifboX sinov to‘plami

[Qoidalar](../docs/rules-uz-latn.md) · [JSON Schema](case.schema.json) · [Misollar](corpus/latin.jsonl)

Node.js 22 yoki yangiroq versiyada loyiha ildizidan ishga tushiring.

~~~sh
cd tests
npm ci --ignore-scripts
npm test
~~~

PR 1 format, kodlar va oraliqlarni tekshiradi. PR 2 da loyiha ildizidan `sh tests/check-core.sh` buyrug‘i Rust natijalarini ham tekshiradi. fixtures.cjs markerlarni ajratadi. Rust sinovi matn, ogohlantirishlar va ikkala kodlashdagi oraliqlarni solishtiradi.

Har bir corpus/*.jsonl faylida bitta satrga bitta UTF-8 JSON obyekt yoziladi. id butun to‘plamda yagona. source misol kelib chiqishini bildiradi. from va to turli profil bo‘lishi kerak. input asl matn, expected kutilgan natija.

- proposed — ekspert ko‘rigiga taklif. Format xatosi CI ni to‘xtatadi, imlo natijasi hozircha taklif.
- confirmed — til mutaxassisi tasdiqlagach source maydoniga ko‘rik havolasini qo‘shing. PR 2 dan natija mosligi majburiy.
- rejected — rad etilgan misol. reason majburiy, misol tarix uchun qoladi.

Ogohlantirishlarni warnings ro‘yxatiga manba tartibida yozing. Har kodga input va expected ichida bittadan ⟦…⟧ juftligi mos keladi. Markerlar olib tashlangach oraliqlar UTF-16 birliklari va UTF-8 baytlarida hisoblanadi. Boshlanish kiradi, oxiri kirmaydi.

Markerlar matnning o‘zida bo‘lsa yoki oraliqlar kesishsa, markers=false qo‘ying va ranges ro‘yxatida har kodga sourceRange va outputRange yozing. protectedRanges ixtiyoriy. Qo‘lda berilgan barcha oraliqlar markersiz matndagi UTF-16 birliklarida. Korpusda faqat bo‘sh bo‘lmagan oraliqlar yoziladi.
