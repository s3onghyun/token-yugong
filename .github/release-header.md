<img src="https://github.com/s3onghyun/token-yugong/raw/v@VERSION@/docs/hero.gif" width="584" alt="Grandpa Yugong digging, napping at the limit, and starting again at the reset">

**Grandpa Yugong moves a mountain one token at a time.** A pixel-art menu-bar pet for your Claude Code and Codex usage limits: his carrier fills with your 5-hour limit, he naps when it runs out, and the mountain wears down with every token.

## Install
1. Download `TokenYugong-@VERSION@-macos-universal.zip` below (and its `.sha256` if you want to verify: `shasum -a 256 -c TokenYugong-@VERSION@-macos-universal.zip.sha256`). macOS 13 or later, Apple silicon or Intel.
2. Unzip and move `TokenYugong.app` to Applications.
3. Open it. The app is signed with a Developer ID and notarized by Apple, so it opens without an **Open Anyway** step.

Or with Homebrew:

```sh
brew trust s3onghyun/tap        # once (Homebrew 6.0+)
brew install --cask s3onghyun/tap/token-yugong
```

Upgrade later with `brew update && brew upgrade --cask s3onghyun/tap/token-yugong`. Installed before Homebrew 6.0? Run `brew trust s3onghyun/tap` once; otherwise `brew upgrade` silently skips this app.

Then connect Claude Code: **Connect** in the app's first-run guide does it in one click, after showing you the change ([details](https://github.com/s3onghyun/token-yugong#connect-claude-code)). Codex needs no setup.

## Linux desktop beta
The Linux Tauri desktop beta is available below as AppImage and `.deb` assets. Download the
matching `.sha256` file with the asset you choose, then verify it with `sha256sum -c <file>.sha256`.
Windows beta installers remain CI-only while the project seeks OSS code signing.

## Privacy
No account, no analytics, no telemetry. The app reads Claude Code, Codex and Gemini CLI files on your Mac. Its only network requests are a once-a-day check of this repository's latest release (can be turned off) and, only if you paste a key, the OpenAI costs or DeepSeek balance API. [Everything it reads](https://github.com/s3onghyun/token-yugong#privacy).

Made by one person with AI coding assistants. Code MIT; the character art is all rights reserved (personal-use grant). Feedback and translations welcome in Issues.

## What's new
