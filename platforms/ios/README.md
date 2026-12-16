# AlifboX • iOS

iOS 16 va yangi versiyalar uchun klaviatura kengaytmasi va uni sozlash ilovasi. Loyiha iPhone va iPad’ni nishonga oladi. Asosiy ilovada yo‘riqnoma va matn sinov maydoni bor.

## O‘rnatish

1. Mac’da Xcode va Rustup kerak. Loyiha ildizida kerakli Rust nishonlarini qo‘shing.
2. `platforms/ios/AlifboX.xcodeproj` loyihasini Xcode’da oching. AlifboX sxemasini tanlang. Jismoniy qurilma uchun AlifboX va Keyboard targetlarida Signing & Capabilities bo‘limidan o‘z jamoangizni belgilang. Kerak bo‘lsa, ikkala bundle ID’ni o‘zgartiring. Kengaytma ID’si ilova ID’si va `.keyboard` qo‘shimchasidan iborat.
3. Run bilan ilovani o‘rnating. Settings → General → Keyboard → Keyboards → Add New Keyboard orqali AlifboX’ni qo‘shing. Allow Full Access kerak emas.
4. Ilovadagi sinov maydonini bosing. Globus tugmasi bilan AlifboX’ga o‘ting. `choy` yozing va AlifboX yozuvli bo‘sh joy tugmasini bosing. Natija `çoy` va bitta bo‘sh joy bo‘lishi kerak.
5. Olib tashlash uchun tizim klaviaturasiga qayting va klaviaturalar ro‘yxatidan AlifboX’ni olib tashlang.

~~~sh
rustup target add aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios
open platforms/ios/AlifboX.xcodeproj
~~~

Simulyator arxivini faqat Apple Silicon Mac’dagi iOS Simulator uchun ishlating. ZIP’ni ochib, AlifboX.app faylini ishga tushirilgan simulyatorga sudrab o‘tkazing. iPhone uchun imzolash alohida bajariladi.

## Yozish va maxfiylik

- **A → Ö** holatida bo‘sh joy joriy so‘zni 1995 yozuvidan 2026 yozuviga o‘giradi. **A → A** asl yozuvni saqlaydi. **ABC** maydon uchun konvertatsiya o‘chirilganini bildiradi.
- Maxsus qatorda o‘, g‘, sh, ch va tutuq belgisi bor. Shift ikki marta bosilsa, katta harflar rejimi yoqiladi. Enter avval yozilayotgan so‘zni o‘giradi, keyin qator tashlaydi yoki maydon amalini bajaradi.
- Swift faqat kengaytma belgilagan joriy so‘zni saqlaydi. Hujjatning oldingi va keyingi matni so‘ralmaydi. Maydon almashsa, joriy so‘z tozalanadi. Uzunligi 256 UTF-16 birligidan ortiq yoki raqamli so‘zlar, himoyalangan matn va ogohlantirishli natijalar o‘zgarishsiz qoladi.
- Avtomatik rejim faqat maxfiy emasligi aniq bo‘lgan default, asciiCapable yoki webSearch turidagi maydonlarda yoqiladi. Ilova bildirgan maydon turiga bog‘liq. Maxfiy, raqamli, e-pochta, URL va noma’lum maydonlarda konvertatsiya o‘chiq. Ayrim ilovalar tashqi klaviaturani qabul qilmasligi mumkin.
- `RequestsOpenAccess` qiymati false. Kengaytmada tarmoq so‘rovi, buferni o‘qish va tugma jurnali yo‘q.

## Tekshirish

~~~sh
bash platforms/ios/check.sh
SIMULATOR_UDID="<UDID>" bash platforms/ios/Checks/simulator.sh
~~~

Birinchi buyruq macOS’da Swift va Rust’ni ulab ishlatadi, ikkinchisi shu testni ishga tushgan iOS Simulator ichida bajaradi. Sinov muharriri har tugmadan keyingi belgilangan va yakuniy matnni tekshiradi. Xcode UI sinovi uchun alohida simulyatorda AlifboX’ni faol tanlang, apparat klaviaturasini uzing va Product → Test buyrug‘ini bajaring. Kutiladigan satr `çoy şahar Ğişt choy `. So‘ng Notes’da matn, kursor va maydon almashishini ham tekshiring.

Xcode loyihasi repozitoriyga kiritilgan. Targetlar o‘zgarsa, `platforms/ios` ichida XcodeGen 2.49.1 bilan `xcodegen generate` bajaring. Swift uchun Engine va Composer manbalari macOS adapteri bilan umumiy, Rust kutubxonasi `packages/ffi` ichida. Xcode Build Phase `rust.sh` orqali mos arxitekturalarni yig‘adi.
