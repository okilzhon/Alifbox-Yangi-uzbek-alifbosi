# AlifboX Android • PR 9

Android 7.0+ uchun tizim klaviaturasi. Universal sinov APK’siga ARM64, ARMv7, x86-64 va x86 kutubxonalari kiritiladi. Paket nomi `uz.alifbox.ime`. GitHub reliz APK’si loyiha egasining reliz kaliti bilan imzolanadi, mahalliy yig‘ilgani esa debug kaliti bilan. Play Store tarqatmasi emas.

## Ishga tushirish

1. GitHub relizidagi `AlifboX-Android.apk` (yoki o‘zingiz yig‘gan `dist/AlifboX-Android-debug.apk`) faylini sinov telefoniga o‘rnating va AlifboX’ni oching.
2. **Klaviaturani yoqish** tugmasini bosing. Android sozlamalarida AlifboX’ni yoqing. Tizim klaviaturasi kiritilayotgan matnga kirish imkoniga ega bo‘ladi. Faqat ishonchli paketni o‘rnating.
3. Ilovaga qayting va **AlifboX’ni tanlash** tugmasi orqali faol klaviaturani almashtiring.
4. Sinov maydonida `choy` yozib, **AlifboX** yozuvli bo‘sh joy tugmasini bosing. Natija `çoy` va bitta bo‘sh joy bo‘lishi kerak.

**o‘ → ö** avtomatik Latin1995 → Latin2026 o‘girishni yoqadi. **o‘ → o‘** asl matnni qoldiradi. Xira **o‘ → o‘** maydon turiga ko‘ra o‘girish o‘chganini bildiradi. So‘z yozilayotganda bo‘sh joy tugmasi Space bosilgach nima chiqishini ko‘rsatadi, masalan `→ çoy`. Globus tugmasi boshqa klaviaturani tanlaydi. Shift’ni ikki marta bosish katta harflarni yoqadi. Maydon so‘ragan bo‘lsa, gap yoki so‘z boshida Shift o‘zi yoqiladi. **?123** raqam va belgilarni ochadi. O‘chirish tugmasi bosib turilganda ketma-ket o‘chiradi. Space’dan keyin darhol bosilgan O‘chirish o‘girishni bekor qiladi: `çoy ` yana `choy ` bo‘ladi. Kursor surilsa yoki harf, belgi, Enter, o‘girish yoki globus tugmasi bosilsa, bu imkon yo‘qoladi. Enter maydon amalini yozadi, masalan **Keyingi** yoki **Izlash**. Enter avval yozilayotgan so‘zni o‘giradi, keyin amalni bajaradi: chatda `choy` va **Yubor** `çoy` yuboradi. Klaviatura telefonning tungi mavzusiga moslashadi.

Olib tashlashdan avval globus tugmasi orqali avvalgi klaviaturangizga qayting. So‘ng Android ilovalar ro‘yxatidan AlifboX’ni o‘chiring.

## Ishlash tartibi

Klaviatura alohida `:ime` jarayonida ishlaydi. Ruxsat etilgan oddiy matn maydonida joriy so‘z Android kompozitsiyasida ko‘rinadi. Space bosilganda JNI ko‘prigi ko‘pi bilan 256 ta UTF-16 birligini Rust yadrosiga uzatadi. Raqamli, himoyalangan va ogohlantirishli tokenlar asl holicha qoladi. Maydon almashtirilganda vaqtinchalik so‘z tozalanadi.

Parol, PIN, e-pochta, URL, noma’lum maydonlar, takliflar yoki shaxsiylashtirish taqiqlangan kontekstlarda avtomatik rejim ishlamaydi. Bu tekshiruv ilovaning EditorInfo ma’lumotiga bog‘liq. Klaviatura hujjat matnini so‘ramaydi, yozilgan so‘zlar jurnalini yuritmaydi va INTERNET ruxsatini talab qilmaydi. Hozirgi versiya ekrandagi tugmalarni qamrab oladi. Tashqi jismoniy klaviatura va joylangan matn avtomatik o‘girilmaydi.

## Yig‘ish

macOS yoki Linux x86-64 muhitida JDK 17, Rustup, zip, Android SDK Platform 35, Build Tools 35.0.0 va NDK r27c kerak. `ANDROID_HOME` SDK katalogiga, `ANDROID_NDK_HOME` NDK katalogiga yo‘naltiriladi. Loyiha ildizidan bajaring.

~~~sh
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android i686-linux-android
cargo test --locked -p alifbox-android
bash platforms/android/build.sh
~~~

Yig‘ish skripti `target/android/debug.p12` mahalliy sinov kalitini yaratadi, APK imzosini tekshiradi va INTERNET ruxsatini topsa xato bilan tugaydi. Sinov kaliti maxfiy tarqatma kaliti sifatida ishlatilmasin. Reliz uchun `ANDROID_RELEASE_KEYSTORE` reliz kaliti faylini ko‘rsatadi: skript `dist/AlifboX-Android.apk` ni yaratadi, `apksigner` esa parolni terminalda so‘raydi. Kalit fayli va parol repoga qo‘yilmaydi. Ular yo‘qolsa, ilova yangilanishini chiqarib bo‘lmaydi.

## Alohida ilovada sinash

Android 11 AOSP uchun alohida emulyator tanlang. Sinov ekrani 1080 × 1920, 420 dpi, portret rejimi va standart uch tugmali navigatsiyaga mo‘ljallangan. `ANDROID_SERIAL` aynan shu emulyatorga yo‘naltirilishi kerak. AlifboX’ni o‘rnatib, faol klaviatura qilib tanlang.

~~~sh
bash platforms/android/tests/probe.sh
python3 platforms/android/tests/emulator.py
~~~

Sinov `uz.alifbox.probe` paketini o‘rnatadi va ekrandagi tugmalarni bosadi. Tekshiruv matn, sun’iy parol, PIN, e-pochta har tahrirga 400 ms kechikib javob beradigan matn maydonida hamda **Yubor** amalli maydonda bajariladi. Kutiladigan holat `Result YYYYYY`. Sinovdan so‘ng `adb uninstall uz.alifbox.probe` bilan ushbu ilovani olib tashlash mumkin.

### Tekshirilgan versiya

0.2.2 Android 11 AOSP ARM64 emulyatorida tizim IME sifatida yoqildi. Yorug‘ va tungi mavzu, harf ko‘rinishi, bosib turib o‘chirish, ism maydonida avtomatik katta harf (`Çoy Şahar `) va Enter yozuvi 0.2.1 da qo‘lda tekshirildi. Alohida ilova matn maydonida `çoy şahar Ğişt choy choy ` natijasini tasdiqladi. Bunda Backspace bilan tuzatish, avtomatik rejimni o‘chirish va Space’dan keyingi O‘chirish bilan o‘girishni bekor qilish sinaldi. Har tahrirga 400 ms kechikib javob beradigan maydonda `şahar çoy ` chiqdi: kechikkan tanlov xabarlari so‘zni bo‘lmaydi. **Yubor** amalli maydonda `choy` + Enter amal bajarilishidan oldin `çoy` bo‘ldi; 0.2.1 bu sinovda `choy` yuborgan. Parol, PIN va e-pochta o‘zgarishsiz qoldi. Sinov natijasi `Result YYYYYY`. Boshqa uchta ABI yig‘ildi, lekin ishga tushirib tekshirilmadi. Jismoniy telefon va uchinchi tomon ilovalari hali sinalmagan.
