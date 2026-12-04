# File Crypto

<img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=Dart&logoColor=white"> <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=Flutter&logoColor=white"> <img src="https://img.shields.io/badge/Android-34A853?style=for-the-badge&logo=Android&logoColor=white"> <img src="https://img.shields.io/badge/Windows-0078D4?style=for-the-badge&logo=Windows&logoColor=white"> <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=Linux&logoColor=white"> <img src="https://img.shields.io/badge/MacOS-FA243C?style=for-the-badge&logo=Apple&logoColor=white">

> A cross-platform tool for encrypting and decrypting files using **ChaCha20-Poly1305 (AEAD)** with **PBKDF2-HMAC-SHA256**.

## Preview

<div align="center">
  <table>
    <tr align="center">
      <th>Encryption</th>
      <th>Decryption</th>
      <th>Set Password</th>
    </tr>
    <tr align="center">
      <td><img src="ScreenShot/encrypt.png" width="250"/></td>
      <td><img src="ScreenShot/decrypt.png" width="250"/></td>
      <td><img src="ScreenShot/password.png" width="250"/></td>
    </tr>
  </table>
</div>

## Features

- **Authenticated Encryption (v2)**: Encrypt and decrypt files with **ChaCha20-Poly1305 AEAD**, per-file 16-byte random salt, 12-byte random nonce, and **PBKDF2-HMAC-SHA256** (100,000 iterations) with AAD header authentication.
- **Backward Compatibility**: Automatically detects and decrypts legacy v2.0.1 `.chacha` files.
- **Background Isolate Processing**: Non-blocking encryption/decryption keeps the UI responsive even on large files.
- **Modern Material 3 UI**: Light/Dark/System theme toggle, English & Korean localization, drag & drop support, password confirmation & strength indicator, tab queue persistence, Undo file removal, and per-file batch result summaries.
- **Cross-Platform**: Android, Windows, macOS, and Linux.

## Install

- **Windows, macOS, Linux**

  - <a href="https://github.com/kuper0201/FileCrypto_Flutter/releases/latest">GitHub Release</a>

- **Android**

  <a href='https://play.google.com/store/apps/details?id=com.intejor.file_crypto&pcampaignid=pcampaignidMKT-Other-global-all-co-prtnr-py-PartBadge-Mar2515-1'><img width="250" alt='Get it on Google Play' src='https://play.google.com/intl/ko/badges/static/images/badges/en_badge_web_generic.png'/></a>

## Usage

### Encryption

1. Add files via the drop zone, **+ Add** button, or drag & drop.
2. Click the **Encrypt** button.
3. Enter and confirm your password.
4. Encrypted `.chacha` files are saved to your `Documents/FileCrypto` folder (or your selected folder on Android).

### Decryption

1. Switch to the **Decrypt** tab and add `.chacha` files.
2. Click the **Decrypt** button.
3. Enter the password used for encryption.
4. Verified and restored files are saved to your output folder.

## Change Log

### v2.1.0 (2026-12-04)

- Upgraded to v2 `.chacha` format with **PBKDF2-HMAC-SHA256** (100k iterations, random 16-byte salt, AAD header authentication) while keeping full backward compatibility with v2.0.1 files.
- Redesigned UI with Material 3: Light/Dark theme switch, English & Korean localization, password confirmation & strength meter, preserved queues across tabs, Undo removal, and detailed batch results with **Open Folder** shortcut on desktop.
- Moved file crypto to background Isolates (`Isolate.run`) for smooth non-blocking performance.
- Replaced discontinued `shared_storage` plugin with native AndroidX `DocumentFile` SAF integration.

### 2024.03.26

- Bug Fix: Generate a new filename when output file names collide.
