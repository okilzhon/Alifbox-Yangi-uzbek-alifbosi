# AlifboX macOS · PR 5

Swift va AppKit muharriri Rust yadrosini statik kutubxona orqali chaqiradi. Ishlatish uchun internet, Node.js, Rust yoki brauzer kerak emas. macOS 13 va keyingi tizimlar uchun mo‘ljallangan. Hozirgi yig‘ilma Apple Silicon uchun, macOS 27.2.1 da tekshirildi.

## Ishlatish

1. dist/AlifboX.app ni oching yoki dist/AlifboX-arm64.zip ni arxivdan chiqaring. Bu lokal ad-hoc imzoli sinov versiyasi. Apple notarizatsiyasidan o‘tmagan.
2. Chap maydonda matn yozing. O‘ng maydonda natija har tahrirdan keyin yangilanadi. Noaniq joylar sariq rangda ko‘rinadi.
3. «So‘z tugaganda almashtirish»ni yoqing va avvalgi lotinda yozing. Masalan, Shahar so‘zidan keyin bo‘sh joy yoki Enter bosilganda chap maydonda Şahar hosil bo‘ladi. Darhol ⌘Z bosish avtomatik tahrirni bekor qiladi.
4. «Yo‘nalish» natijani chapga ko‘chiradi. «Tiklash» asl matnni qaytaradi. Yangi tahrir boshlanganida tiklash nusxasi bekor qilinadi. Natijani ⌘⇧C bilan nusxalash mumkin.

Avtomatik almashtirish faqat AlifboX muharririda avvalgi lotindan yangi lotinga ishlaydi. Dastur boshqa ilovalarning klaviaturasini kuzatmaydi. Global tugma yozuvi va tarmoq ruxsati yo‘q. Yozilgan matn faylga saqlanmaydi. Oyna yopilganda matn yo‘qoladi.

IME bilan tahrirlash davomida, tanlangan matn ustida, so‘z o‘rtasida yoki so‘zda ogohlantirish bo‘lsa avtomatik almashtirish bajarilmaydi. Satr boshidan kursorgacha 8192 UTF-16 birligidan oshsa faqat natija maydoni yangilanadi. Xorijiy so‘zlar ham o‘zgarishi mumkin.

## Qurish va tekshirish

Xcode Command Line Tools va loyiha belgilagan Rust vositalari kerak. Korpus uchun Node.js 22+ va tests paketining bog‘liqliklari ishlatiladi. Loyiha ildizidan quyidagi buyruqlarni bajaring.

~~~sh
npm ci --prefix tests --ignore-scripts
cargo test --locked -p alifbox-ffi
bash platforms/macos/build.sh test
~~~

Oddiy yig‘ish uchun test argumentini olib tashlang. Ilova va ZIP platforms/macos/dist ichiga yoziladi. Sinxronlanadigan papkada Finder ayrim qo‘shimcha atributlarni qayta qo‘shishi mumkin. Skript ZIP nusxasini vaqtinchalik papkaga chiqarib, imzosini qat’iy tekshiradi.

Tests.swift PR 1 korpusidagi matnlar, ogohlantirishlar va UTF-16 oraliqlarini Swift → C ABI → Rust orqali solishtiradi. Alohida sinovlar AppKit maydoniga belgilar kiritadi va tahrirlash, so‘z chegarasi, bekor qilish, IME, URL, aralash yozuv va kechikkan hisoblashlarni tekshiradi. Testlar tizimga sun’iy global klaviatura hodisalarini yubormaydi.
