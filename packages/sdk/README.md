# AlifboX SDK · 0.1.0

Mahalliy ESM paketi. Natija, ogohlantirishlar va imlo qoidalari Rust yadrosidan keladi. npm registriga chiqarilmagan.

~~~ts
import { createConverter } from 'alifbox'

const engine = await createConverter()
const result = engine.convert('O‘zbekiston uchun', {
  from: 'uz-Latn-1995',
  to: 'uz-Latn-2026'
})
console.log(result.text) // Özbekiston uçun
~~~

Teskari yo‘nalish uchun from va to qiymatlarini almashtiring. convert sinxron ishlaydi. Natijada text, warnings va rulesVersion mavjud. Har bir ogohlantirish code, sourceRange va outputRange qaytaradi. Indekslar UTF-16 birliklarida, oxirgi chegara kirmaydi. Masalan, `🙂sh sH` ichidagi birinchi sh ni saqlash uchun `protectedRanges: [[2,4]]` bering.

### Yuklash va xatolar

Standart modul bitta JS muhitida qayta ishlatiladi. Node.js paket faylini diskdan o‘qiydi. Brauzerda index.js, binding.js va engine_bg.wasm bir papkada bo‘lsin. Brauzer JS modulining yonidan WASM faylini shu saytning o‘zidan bir marta yuklaydi. Boshqa domenga yo‘naltirishga ruxsat yo‘q. Modullarni yig‘uvchi vosita fayl joyini o‘zgartirsa, `createConverter({wasm})` ga sayt ichidagi URL, ishonchli baytlar yoki WebAssembly.Module bering. Har bir maxsus manba alohida instansiya yaratadi. Tarmoq orqali matn yuborilmaydi.

AlifboxError.code qiymatlari — INIT_FAILED (modul yuklanmadi), INVALID_TEXT (juftsiz surrogat, index maydoni bilan), INVALID_RANGE (noto‘g‘ri oraliq), UNSUPPORTED_PAIR (noto‘g‘ri profil juftligi). Qayta urinish uchun createConverter ni qayta chaqirish mumkin. Masofaviy zaxira xizmat yo‘q.

### Loyiha ildizidan sinash

Yangi muhit uchun Node.js 22.12+, npm, Rustup va rust-toolchain.toml dagi vositalar kerak. Paketni qurish uchun wasm-bindgen CLI 0.2.105 talab qilinadi. Joriy ish papkasida mahalliy vositalar avtomatik tanlanadi.

~~~sh
cargo install wasm-bindgen-cli --version 0.2.105 --locked
npm ci --prefix tests --ignore-scripts
npm ci --prefix packages/sdk --ignore-scripts
(cd packages/sdk && npx playwright install --only-shell chromium firefox webkit)
npm --prefix packages/sdk run build
npm --prefix packages/sdk test
~~~

Faqat Node.js uchun `npm --prefix packages/sdk test -- --node-only`. Lokal sinov sahifasi uchun `npm --prefix packages/sdk run demo`. Terminalda ko‘rsatilgan lokal manzilni oching.

Sinov native Rust natijasini PR 1 korpusi bilan, keyin har bir SDK natijasini native Rust bilan solishtiradi. PR 3 sinovida proposed misollar ham qat’iy tekshiriladi. Bu imlo tasdig‘i o‘rnini bosmaydi.

Demo sahifasida CSP faqat shu saytdagi skriptlar va aniq WASM manziliga ruxsat beradi. Playwright sinovi modul yuklangach yangi so‘rov bo‘lmasligini va WASM taqiqlanganda INIT_FAILED chiqishini tekshiradi. MDN browser-compat-data 8.1.13 bo‘yicha script-src ichida wasm-unsafe-eval Chrome 97, Firefox 102 va Safari 16 dan mavjud. Bu faqat CSP direktivasi bo‘yicha ma’lumot. Brauzerlarning ushbu eski versiyalarida SDK sinalmagan.
