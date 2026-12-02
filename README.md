# Token Yugong 愚公

**Your AI limits, at a glance.** Claude, Codex, Grok and more — one small companion in your Mac menu bar.

```sh
brew install --cask s3onghyun/tap/token-yugong
```

[Download for macOS](https://github.com/s3onghyun/token-yugong/releases/latest) · macOS 13+ · Apple silicon & Intel · signed and notarized releases

![Token Yugong's provider popover, shown with invented example data](docs/provider-popover.png)

The image shows the development version with example data. Released versions can look different until the next release.

## Set up provider readings

Token Yugong needs [quota-axi](https://github.com/kunchenguid/quota-axi) installed separately. It requires Node.js 22.19 or newer:

```sh
npm install -g quota-axi
quota-axi --json --max-age 5m
```

Open Token Yugong after installing it. The app searches `/opt/homebrew/bin`, `/usr/local/bin`, and its inherited `PATH` for `quota-axi`. If Node or quota-axi is installed in a shell-only directory, make it available to apps launched by macOS as well. Sign in to each provider using its own supported setup; the popover shows a hint when quota-axi reports an authentication problem. Some providers require a one-time Keychain permission: run `quota-axi --allow-keychain-prompt` in Terminal and follow its prompt. See [quota-axi's setup and provider notes](https://github.com/kunchenguid/quota-axi#quick-start).

Homebrew may ask you to trust the tap first: `brew trust s3onghyun/tap`. The cask currently installs Yugong only; it does not install quota-axi or Node.js. Alternatively, download the universal ZIP from Releases, unzip it, move the app to Applications, and open it. The multi-provider interface described here is in development; the current release may not include it yet.

## Reading the popover

Each configured provider gets a row with its plan, session and weekly percentages **remaining**, relative reset times, and a pace dot. Green means on track or behind the reset clock; orange means usage is ahead of the clock; gray means pace is unknown or unavailable. A dash means a window was not reported. Other reported windows appear beneath the row. Providers quota-axi identifies as not set up are omitted; authentication errors and other unavailable states show a hint instead of a guessed number.

The header highlights the lowest reported percentage across providers. Yugong's menu-bar state follows that same tightest window. Select **Show Yugong** to expand the scene. The menu-bar number is a percentage used by default, and can be changed in Settings.

Yugong refreshes on its existing cadence and runs `quota-axi --json --max-age 5m`, allowing quota-axi to reuse a recent reading. The app does not read provider credentials. quota-axi handles provider authentication and may contact provider services or delegate expired-session renewal to the relevant CLI; its documentation describes these behaviors. Stale, untrusted, expired and share-of windows are not used as the tightest quota. Local Claude, Codex and Gemini token event logs are still scanned to animate Yugong and count the mountain's progress; they are not quota sources.

## Development

```sh
swift build --product TokenPet
./test.sh
```

Render the popover offscreen from synthetic data:

```sh
swift run TokenPet --render /tmp/yugong-preview --provider-mock docs/mock/providers.json --lang en
```

The separate Linux/Windows desktop beta is in [`desktop/`](desktop/); this macOS change does not change its data sources. See [CONTRIBUTING.md](CONTRIBUTING.md) and [release documentation](docs/release.md). Code is MIT licensed; character art has a separate [license](assets/LICENSE.md).
