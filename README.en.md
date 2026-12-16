<p align="center"><a href="README.md">O‘zbekcha</a> · <b>English</b></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.png">
    <img src="docs/assets/banner-light.png" width="880" alt="AlifboX: O‘zbekiston → Özbekiston, choy, shahar → çoy, şahar, G‘isht → Ğişt">
  </picture>
</p>

<h3 align="center">Type as usual. AlifboX switches your words to the new Latin letters.</h3>

<p align="center">
An open-source app that converts Uzbek text between the 1995 Latin script and the proposed 2026 Latin script, and back.<br>
The web converter runs in your browser, and the keyboards convert words while you type.<br>
Your text does not leave your device.
</p>

<p align="center">
  <a href="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/tag/v0.1.0-beta"><img src="https://img.shields.io/github/v/release/okilzhon/Alifbox-Yangi-uzbek-alifbosi?include_prereleases&label=release&color=314ee7" alt="Release"></a>
  <img src="https://img.shields.io/badge/status-beta-f59e0b" alt="Status: beta">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/okilzhon/Alifbox-Yangi-uzbek-alifbosi?label=license&color=19765a" alt="License: MIT"></a>
  <a href="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/actions/workflows/corpus.yml"><img src="https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/actions/workflows/corpus.yml/badge.svg" alt="Spelling tests"></a>
</p>

<p align="center">
  <a href="https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/"><img src="https://img.shields.io/badge/Try_it_online-314EE7?style=for-the-badge" alt="Try it online"></a>
  &nbsp;
  <a href="#download"><img src="https://img.shields.io/badge/Download-151F3A?style=for-the-badge" alt="Download"></a>
</p>

<p align="center">
  <a href="#download">Download</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#examples">Examples</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="DEVELOPERS.md">For developers</a>
</p>

> [!WARNING]
> **Beta.** A linguist has not yet approved the spelling rules: the 2026 script is used as a proposal, and AlifboX is not an official source. The keyboards were tested only on an emulator, in a container and on one Mac. Windows, macOS and Linux packages have no trusted digital signature; the Android APK is signed with the project key. Check important text yourself.

## Download

| Platform | Download | Test status |
|---|---|---|
| <img src="docs/assets/icons/web.svg" width="16" height="16" alt=""> **Web**<br><sub>In the browser · works offline</sub> | **[Open the site](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/)** | Automatic: Chromium, WebKit, Firefox |
| <img src="https://cdn.simpleicons.org/android/6e7781" width="16" height="16" alt=""> **Android** 7.0+<br><sub>Keyboard · 0.2.2</sub> | **[APK](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Android.apk)** | Automatic on an emulator. Not tested on a phone |
| <img src="docs/assets/icons/windows.svg" width="16" height="16" alt=""> **Windows** 10, 11<br><sub>Keyboard (TSF) · 0.1.0</sub> | **[x64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Windows-x64.zip)** · **[ARM64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-Windows-ARM64.zip)** | Not yet tested on Windows |
| <img src="https://cdn.simpleicons.org/apple/6e7781" width="16" height="16" alt=""> **macOS** 13+<br><sub>Apple Silicon · 0.1.0</sub> | **[Keyboard](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboXInput-arm64.zip)**<br>**[Converter window](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/AlifboX-arm64.zip)** | Automatic, plus manual on one Mac |
| <img src="https://cdn.simpleicons.org/linux/6e7781" width="16" height="16" alt=""> **Linux**<br><sub>Debian 13 · 0.1.0</sub> | IBus: **[amd64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/ibus-alifbox_0.1.0_amd64.deb)** · **[arm64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/ibus-alifbox_0.1.0_arm64.deb)**<br>Fcitx5: **[amd64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/fcitx5-alifbox_0.1.0_amd64.deb)** · **[arm64](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/download/v0.1.0-beta/fcitx5-alifbox_0.1.0_arm64.deb)** | Automatic in a Debian 13 container |
| <img src="https://cdn.simpleicons.org/apple/6e7781" width="16" height="16" alt=""> **iOS** 16+<br><sub>Keyboard extension</sub> | No ready package.<br>[Build with Xcode](platforms/ios/README.md) | Logic tests only |
| **Font**<br><sub>For websites · AlifboX Sans 1.0</sub> | **[WOFF2, TTF and CSS](fonts/alifbox-sans/README.md)** (Uzbek guide) | Rendering: Chromium, WebKit, Firefox |

**Which file?** Windows: x64 for Intel or AMD PCs, ARM64 for PCs with an ARM processor. Linux: pick IBus or Fcitx5, whichever your desktop uses, and the architecture that `dpkg --print-architecture` shows.

All files and SHA-256 checksums: [v0.1.0-beta release](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/releases/tag/v0.1.0-beta). The release number (`v0.1.0-beta`) applies to the whole project. Each package has its own version: the Android app is 0.2.2, and the Linux packages and the Rust core are 0.1.0. They are updated separately.

## Installation

<details>
<summary><b>Web</b></summary>

Open the [site](https://okilzhon.github.io/Alifbox-Yangi-uzbek-alifbosi/) and type or paste text into the left field. After the first visit, the site also works without internet ([details](apps/web/README.md)).
</details>

<details>
<summary><b>Android</b></summary>

1. Download `AlifboX-Android.apk` on your phone and open it. The phone will ask for permission to install from an unknown source: allow it only for this file.
2. Open the AlifboX app and tap **Enable keyboard** (Klaviaturani yoqish). Android warns that any keyboard can see the text you type. AlifboX does not ask for internet permission.
3. Go back to the app and tap **Select AlifboX** (AlifboX’ni tanlash).
4. In the test field, type `choy` and press Space. `çoy` should appear.
</details>

<details>
<summary><b>Windows</b></summary>

1. In Windows settings, add the **Uzbek (Latin)** language.
2. Extract the ZIP to a separate folder. In a normal PowerShell, run `.\Check.exe` from that folder. It should print `AlifboX COM smoke test OK`.
3. Open PowerShell as administrator, go to the folder, and run `.\Setup.ps1 Install`.
4. Add AlifboX to the Uzbek (Latin) keyboard list and select it with **Win + Space**.

The package is not signed, so SmartScreen or the PowerShell execution policy may block it. Details: [Windows guide](platforms/windows/README.md).
</details>

<details>
<summary><b>macOS</b></summary>

The apps have not been notarized by Apple, so macOS blocks them the first time you open them.

- **Converter window.** Unzip the file and move `AlifboX.app` to the Applications folder. Try to open it, then click **Open Anyway** in System Settings → Privacy & Security.
- **Keyboard.** Unzip the file. In Finder, open `~/Library/Input Methods` with Go → Go to Folder, and move `AlifboXInput.app` there. Log out and log back in. Then add AlifboX in System Settings → Keyboard → Text Input → Edit → **+**.

Details: [keyboard guide](platforms/macos/InputMethod/README.md).
</details>

<details>
<summary><b>Linux (Debian 13)</b></summary>

Find your architecture with `dpkg --print-architecture`. If your desktop uses IBus, install `ibus-alifbox`. If it uses Fcitx5, install `fcitx5-alifbox`:

```sh
sudo apt install ./ibus-alifbox_0.1.0_amd64.deb
```

Then select AlifboX from the input method menu. On Ubuntu and other distributions the package may not install. In that case, [build it from source](platforms/linux/README.md).
</details>

<details>
<summary><b>iOS</b></summary>

There is no ready package yet. You can build and install it yourself in Xcode: [iOS guide](platforms/ios/README.md).
</details>

## How it works

1. You type in the usual spelling: `o‘`, `g‘`, `sh`, `ch`.
2. When you press Space, AlifboX converts the word to the new letters: `ö`, `ğ`, `ş`, `ç`. The web converter converts the whole text as you type.
3. Links, email addresses, names starting with @, and words that mix Latin and Cyrillic letters are not changed. Uncertain spots are flagged in the web converter.

<p align="center">
  <img src="docs/assets/demo-web.gif" width="760" alt="Web converter: on the left, text in the 1995 script; on the right, the 2026 script that appears as you type">
  <br><sub>Web converter. Text typed on the left appears immediately in the 2026 script on the right.</sub>
</p>

<p align="center">
  <img src="docs/assets/android-keyboard.png" width="280" alt="Android keyboard: Uzbek quick keys and sample text çoy şahar o‘zbek in the test field">
  <br><sub>Android keyboard. The top row has Uzbek quick keys.</sub>
</p>

## Examples

Only four letters change. The rest stay as they are.

| 1995 | 2026 |
|:---:|:---:|
| Oʻ oʻ | Ö ö |
| Gʻ gʻ | Ğ ğ |
| Sh sh | Ş ş |
| Ch ch | Ç ç |

| Before (1995) | After (2026) |
|---|---|
| O‘zbekiston uchun zamonaviy dasturiy yechimlar yaratish. | Özbekiston uçun zamonaviy dasturiy yeçimlar yaratiş. |
| G'isht va cho‘l | Ğişt va çöl |
| maʼno, Isʼhoq | maʼno, Isʼhoq (the tutuq sign is kept) |

Links are not changed: `https://example.org/shahar` stays as it is.

The reverse direction also works:

| Before (2026) | After (1995) |
|---|---|
| ÇOY, Şahar | CHOY, Shahar |
| Özbekiston uçun | Oʻzbekiston uchun |

The examples come from the [test set](tests/corpus/latin.jsonl) and are waiting for review by a linguist. All rules: [docs/rules-uz-latn.md](docs/rules-uz-latn.md).

## Privacy

- Text is converted on your device. AlifboX does not send text anywhere and does not use a server for conversion.
- The Android keyboard does not ask for internet permission. The iOS extension does not ask for "Full Access".
- The macOS keyboard does not convert text in password fields, terminals or password managers.
- The web converter page loads from GitHub Pages. The text you type does not leave the page.

## FAQ

<details>
<summary><b>Is the 2026 script officially approved?</b></summary>

AlifboX is not an official source and not a government project. The letters of the 2026 profile are based on the source named in the [rules document](docs/rules-uz-latn.md), but a linguist has not yet approved the spelling rules. For official documents, rely on official sources.
</details>

<details>
<summary><b>Is my text sent to the internet?</b></summary>

No. Conversion happens on your device. Details: [Privacy](#privacy).
</details>

<details>
<summary><b>Why do Windows or macOS show a warning?</b></summary>

These packages have no trusted digital signature, and the macOS apps have not been notarized by Apple. You can check the downloaded file against `SHA256SUMS.txt` on the release page.
</details>

<details>
<summary><b>Can I convert from the 2026 script back to the 1995 script?</b></summary>

Yes. The web converter has a button to switch direction. Keyboards convert in the 1995 → 2026 direction while you type.
</details>

<details>
<summary><b>Does it support Cyrillic?</b></summary>

Not yet. AlifboX only converts between the two Latin scripts. Cyrillic ↔ Latin is planned for later stages.
</details>

<details>
<summary><b>What should I do if I see a wrong conversion?</b></summary>

Leave a message in [Issues](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/issues). Write the original text, the expected result and the platform.
</details>

## Roadmap

- [x] Rust core, web converter, and Android, Windows, macOS and Linux keyboards (beta)
- [ ] Confirm the spelling examples with a linguist
- [ ] Testing on a Windows PC, iPhone and Android phones
- [ ] Ready-made package for iOS
- [ ] Release Windows and macOS packages with a trusted signature
- [ ] Next stages: Cyrillic ↔ Latin, spelling check, personal dictionary, TXT/MD/DOCX files ([project document](ALIFBOX_PROJECT.md))

## Contributing

- Report bugs or wrong conversions via [Issues](https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi/issues).
- Spelling examples are in [tests/corpus/latin.jsonl](tests/corpus/latin.jsonl). Before adding a new example, read the [testing guide](tests/README.md).
- If you change the code, run the tests described in the [developer documentation](DEVELOPERS.md).

## For developers

Rust core, WebAssembly and TypeScript SDK, and the build and test commands for each platform: [DEVELOPERS.md](DEVELOPERS.md).

| Folder | Contents |
|---|---|
| [`core/`](core) | Rust core: rules and conversion |
| [`packages/`](packages) | WebAssembly adapter and TypeScript SDK |
| [`apps/web/`](apps/web) | Web converter |
| [`platforms/`](platforms) | Android, iOS, macOS, Windows and Linux keyboards |
| [`tests/`](tests) | Spelling examples and test scripts |
| [`docs/`](docs) | Rules document |

## License

[MIT](LICENSE). You may use, change and distribute the code for any purpose. The license text must be kept in all copies. Third-party libraries: [THIRD_PARTY_LICENSES.txt](THIRD_PARTY_LICENSES.txt). The AlifboX Sans font has its own license: [SIL OFL 1.1](fonts/alifbox-sans/OFL.txt).
