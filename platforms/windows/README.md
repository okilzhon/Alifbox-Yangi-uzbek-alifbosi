# AlifboX klaviaturasi • Windows 10 va 11

Sinov versiyasi 0.1.0. Paketlar raqamli imzosiz. Windows qurilmalarida ishlashi hali tasdiqlanmagan. Avval sinov kompyuterida foydalaning. Windows Settings → System → About → System type bo‘limida protsessorni tekshiring.

| Protsessor | Paket | Sinov doirasi |
| --- | --- | --- |
| Intel yoki AMD x64 | AlifboX-Windows-x64.zip | 64 bitli x64 ilovalar |
| ARM64 | AlifboX-Windows-ARM64.zip | ARM64 ilovalar |

32 bitli va emulyatsiyada ishlaydigan ilovalar uchun moslik kafolatlanmagan.

## O‘rnatish

1. Windows til sozlamalarida Uzbek (Latin) tilini qo‘shing. Interfeys tilini o‘zgartirish shart emas.
2. Mos ZIP faylini alohida papkaga oching. Oddiy PowerShell oynasida shu papkadan `.\Check.exe` ni ishga tushiring. `AlifboX COM smoke test OK` chiqishi kerak.
3. Administrator sifatida tizim arxitekturasiga mos PowerShell oching. Paket papkasiga o‘ting va `.\Setup.ps1 Install` buyrug‘ini bajaring. Skript bajarish siyosati imzolangan fayllarni talab qilsa, imzolangan paket kerak. SHA-256 fayli paket yaxlitligini tekshirishga yordam beradi, muallifni tasdiqlamaydi.
4. Oddiy PowerShell oynasida `.\Check.exe --registered` bilan Windows ro‘yxatidagi xizmatni tekshiring.
5. Uzbek (Latin) tilining klaviaturalar ro‘yxatidan AlifboX’ni qo‘shing va **Win + Space** bilan tanlang. Zarur bo‘lsa, hisobdan chiqib qayta kiring. Avvalgi klaviaturani tanlash avtomatik o‘girishni to‘xtatadi.

O‘rnatish skripti DLL’ni Program Files ichidagi AlifboX Keyboard papkasiga nusxalaydi va COM xizmatini hamda TSF profilini ro‘yxatdan o‘tkazadi. Standart klaviaturani majburan almashtirmaydi. Paketni olib tashlash uchun saqlang.

## Yozishni tekshirish

Oddiy foydalanuvchi sifatida `.\Check.exe --editor` ni oching. Yuqoridagi maydonga belgilarni bittalab klaviaturada yozing. Har bir misol oxirida oddiy **Space** tugmasini bir marta bosing.

| Kiritish | Kutiladigan natija |
| --- | --- |
| choy | çoy |
| shahar | şahar |
| G'isht | Ğişt |
| O‘zbekiston | Özbekiston |
| @shahar | @shahar |
| https://sh.uz/ch | https://sh.uz/ch |

Har safar bitta bo‘sh joy qolishi va kursor uning ortida turishi kerak. Space o‘rniga Enter bosilsa, so‘z o‘giriladi va Enter ilovaning o‘ziga yetadi: yangi qator ochiladi yoki xabar yuboriladi. Shift+Space so‘zni o‘girmaydi. Pastdagi parol maydonida faqat sinov uchun `choy` va bo‘sh joy yozing. Beshta niqob belgisi qolishi kerak. Haqiqiy parol ishlatmang.

Windows 10 va 11 da har ikki arxitekturada Notepad, Word, brauzerdagi matn maydoni va Telegram qoralamasida sinovni takrorlang. Xabar yubormang. Tanlangan matn, so‘z o‘rtasidagi kursor, Ctrl+Space, Enter va bekor qilishni ham tekshiring. Ilova versiyasi, arxitektura, maydon turi va natijani qayd eting. Avtomatik COM tekshiruvi yozish sinovini qamramaydi.

## Cheklovlar va maxfiylik

Xizmat Windows [Text Services Framework](https://learn.microsoft.com/en-us/windows/apps/develop/input/input-method-editor-requirements) orqali ishlaydi. [Sinxron tahrirlash](https://learn.microsoft.com/en-us/windows/win32/api/msctf/nf-msctf-itfcontext-requesteditsession) ruxsati va ilova bildirgan oddiy matn, chat yoki qidiruv maydoni kerak. Maydon turini bildirmaydigan ilovalarda konvertatsiya o‘chadi. Maydon turi to‘g‘riligi ilovaga bog‘liq.

Parol, PIN, noma’lum maydon, faol kompozitsiya yoki faqat o‘qiladigan matn aniqlansa, xizmat matnni olmaydi. Kursor oldidagi ko‘pi bilan 257 ta UTF-16 birligi va keyingi bitta birlik tekshiriladi. Oxirgi so‘z 256 birlikdan uzun, raqamli yoki ogohlantirishli bo‘lsa, xizmat uni o‘zgartirmaydi. Global tugma kuzatuvi, almashuv buferi, matn jurnali va tarmoq so‘rovlari ishlatilmaydi.

## Olib tashlash

Boshqa klaviaturani tanlang va matn muharrirlarini yoping. Dastlabki paket papkasida administrator PowerShell orqali `.\Setup.ps1 Uninstall` ni bajaring. DLL band bo‘lsa, hisobdan chiqib qayta kiring va buyruqni takrorlang. Yangilashdan oldin eski versiyani shu tariqa olib tashlang.

## Manbadan yig‘ish

Loyiha ildizida Rustup, Python 3 va [LLVM-MinGW UCRT](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261202) kerak. LLVM-MinGW katalogini `LLVM_MINGW` orqali ko‘rsating yoki `target/mingw` ga joylang.

~~~sh
rustup target add x86_64-pc-windows-gnullvm aarch64-pc-windows-gnullvm
cargo test --locked -p alifbox-windows
bash platforms/windows/cross-build.sh
~~~

ZIP paketlari `platforms/windows/dist` ichida yaratiladi. Paketlashda Setup.ps1 andozasiga tegishli DLL xeshi va arxitektura yoziladi. Faqat ZIP ichidagi skriptni ishlating. GitHub Actions’dagi Windows keyboard jarayoni paketlarni yig‘adi va alohida Windows runnerlarida COM tekshiruvlarini bajarishga mo‘ljallangan.
