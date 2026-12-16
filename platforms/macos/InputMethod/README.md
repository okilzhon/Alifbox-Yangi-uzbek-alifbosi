# PR 6 · AlifboX Input Method

macOS uchun alohida InputMethodKit klaviaturasi. Swift kontrolleri joriy so‘zni vaqtinchalik belgilaydi. So‘z tugaganda avvalgi lotindan yangi lotinga o‘girishni mahalliy Rust yadrosi bajaradi. PR 5 muharriri va web ilovani ochish shart emas.

## Foydalanish

1. Menyu satridagi klaviatura ro‘yxatidan **AlifboX** ni tanlang. Agar ro‘yxatda ko‘rinmasa, System Settings → Keyboard → Text Input → Edit orqali manbalarni tekshiring.
2. Oddiy matn maydonida `shahar o'z choy ` deb yozing. Oxirgi bo‘sh joydan so‘ng natija `şahar öz çoy ` bo‘ladi. Ko‘chirib joylangan matn o‘zgarmaydi.
3. Esc tugmasi yozilayotgan so‘zni asl shaklida qabul qiladi. Backspace joriy so‘zning oxirgi belgisini o‘chiradi. Enter faol so‘zni o‘giradi va o‘zi ham ilovaga yetib boradi: chatda bitta Enter so‘zni o‘girib, xabarni yuboradi.
4. Avvalgi yozuvga qaytish uchun **ABC** ni tanlang. Yangilashdan keyin eski oynada matn o‘zgarmasa, ishni saqlab, mijoz ilovasini qayta oching.

## Chegaralar va maxfiylik

- Klaviatura faqat faol IMK sessiyasida ishlaydi. Global klaviatura kuzatuvchisi yo‘q. Matn fayl, jurnal, bufer yoki tarmoqqa yuborilmaydi. Sandbox faqat AlifboX ulanish nomini ro‘yxatdan o‘tkazishga alohida ruxsat beradi.
- Secure Event Input yoqilgan, Unicode qo‘llanmaydigan yoki kursor holati noma’lum sessiyalarda o‘girish o‘chadi. Raqamlar Rust ga yuborilmaydi. Ilovalar maxfiy deb belgilamagan oddiy maydonni parol yoki PIN sifatida ishonchli aniqlab bo‘lmaydi. Shu sabab terminallarda (Terminal, iTerm2, Warp, Ghostty, kitty, Alacritty, WezTerm, Hyper) va parol menejerlarida o‘girish butunlay o‘chiq: `sudo` paroli Secure Event Input’siz so‘raladi.
- Ogohlantirishli yoki 256 UTF-16 birligidan uzun so‘z asl holida qoldiriladi. Bir necha so‘z bo‘ylab tirnoq konteksti saqlanmaydi. Xorijiy so‘zlarga ham almashtirish qoidalari tatbiq etilishi mumkin.
- Kompozitsiyani qo‘llamaydigan va maxsus matn muharrirlarida natija farq qilishi mumkin. Bu Apple Silicon uchun lokal ad-hoc imzoli sinov versiyasi.

## Qurish va sinash

Loyiha ildizida Xcode Command Line Tools va Rust bilan:

~~~sh
bash platforms/macos/InputMethod/build.sh test
bash platforms/macos/InputMethod/install.sh
bash platforms/macos/InputMethod/check-installed.sh
~~~

O‘rnatish shu foydalanuvchining ~/Library/Input Methods papkasiga yangi nusxa qo‘shadi. Mavjud nusxa ustiga yozmaydi. Tekshiruv alohida vaqtinchalik ilova ichida klaviaturani tanlaydi, AppKit, WebKit va NSSecureTextField maydonlarini tekshiradi va avvalgi manbani tiklaydi. Tizim bo‘ylab sun’iy tugma hodisalarini tarqatmaydi. Sinov vaqtida oynani almashtirmang.

O‘chirish uchun ABC ni tanlang, Keyboard sozlamalaridan AlifboX manbasini olib tashlang va faqat ~/Library/Input Methods/AlifboXInput.app nusxasini Finder orqali chiqindiga ko‘chiring. PR 5 ilovasi bundan mustaqil.

## 2026-12-15 · macOS 27.2.1, Apple Silicon

| Muhit | Tekshiruv | Natija |
|---|---|---|
| Telegram macOS | Qidiruv maydonida choy va bo‘sh joy | çoy · xabar yuborilmadi |
| Safari | Lokal sahifadagi asl textarea | çoy · kirish maydonida tekshirildi |
| TextEdit | Yangi sessiyada satr boshida choy va bo‘sh joy | Çoy · bosh harf bilan |
| AppKit test oynasi | shahar o'z choy | şahar öz çoy |
| WKWebView | choy va bo‘sh joy | çoy |
| NSSecureTextField | Sun’iy sinov satri | O‘zgarmadi |
| Microsoft Word | Ilova topilmadi | Sinalmadi, moslik noma’lum |

Telegram xabar muharriri va barcha Safari saytlarida moslik alohida tasdiqlanmagan. Birinchi sintetik sinovda tayyor Unicode matni IMK dan o‘tmadi. Qayta tekshiruvda ilova ichidagi tugma kodlari hamda haqiqiy mijozlarda harfma-harf kiritish ishlatildi.
