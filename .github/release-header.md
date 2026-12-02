<img src="https://github.com/s3onghyun/token-yugong/raw/v@VERSION@/docs/provider-popover.png" width="390" alt="Token Yugong showing sample provider quotas">

**Your AI limits, at a glance.** Claude, Codex, Grok and more — one small companion in your Mac menu bar.

## Install

```sh
brew install --cask s3onghyun/tap/token-yugong
```

Or download `TokenYugong-@VERSION@-macos-universal.zip` below, unzip it and move TokenYugong.app to Applications. The app is signed and notarized; it supports macOS 13+ on Apple silicon and Intel. Verify the ZIP with its `.sha256` file if desired.

Provider readings require [quota-axi](https://github.com/kunchenguid/quota-axi) and Node.js 22.19 or later, installed separately: `npm install -g quota-axi`. Set up your providers with quota-axi; see the [setup guide](https://github.com/s3onghyun/token-yugong#set-up-provider-readings) for executable paths and Keychain access. The Homebrew cask installs Yugong only. Homebrew may ask you to run `brew trust s3onghyun/tap` first.

## Linux desktop beta

The Linux Tauri desktop beta is available below as AppImage and `.deb` assets with checksums. Windows beta installers remain CI-only while the project seeks OSS code signing. The desktop beta does not yet use the macOS multi-provider interface.

## Privacy

Yugong does not read provider credentials. It runs quota-axi, which handles provider authentication and may contact provider services or delegate session renewal to provider CLIs. Local token event logs drive the animation and mountain; the app also checks for updates unless disabled. [Setup and details](https://github.com/s3onghyun/token-yugong#set-up-provider-readings).

Made by one person with AI coding assistants. Code MIT; character art has a separate personal-use license.

## What's new
