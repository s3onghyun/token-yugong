# Token Yugong 愚公

**Your AI limits, at a glance.** Claude, Codex, Grok and more — one small companion in your Mac menu bar.

```sh
brew install --cask s3onghyun/tap/token-yugong
```

[Download for macOS](https://github.com/s3onghyun/token-yugong/releases/latest) · macOS 13+ · Apple silicon & Intel · signed and notarized releases

![Token Yugong's provider popover in a light appearance, shown with invented example data](docs/provider-popover.png)

![Token Yugong's provider popover in a dark appearance, shown with invented example data](docs/provider-popover-dark.png)

The images use invented example data.

## Set up provider readings

Token Yugong needs [quota-axi](https://github.com/kunchenguid/quota-axi) installed separately. It requires Node.js 22.19 or newer:

```sh
npm install -g quota-axi
quota-axi --json --max-age 5m
```

Open Token Yugong after installing it. The app searches `/opt/homebrew/bin`, `/usr/local/bin`, and its inherited `PATH` for `quota-axi`. If Node or quota-axi is installed in a shell-only directory, make it available to apps launched by macOS as well. Sign in to each provider using its own supported setup; the popover shows a hint when quota-axi reports an authentication problem. Some providers require a one-time Keychain permission: run `quota-axi --allow-keychain-prompt` in Terminal and follow its prompt. See [quota-axi's setup and provider notes](https://github.com/kunchenguid/quota-axi#quick-start).

Homebrew may ask you to trust the tap first: `brew trust s3onghyun/tap`. The cask currently installs Yugong only; it does not install quota-axi or Node.js. Alternatively, download the universal ZIP from Releases, unzip it, move the app to Applications, and open it.

## Reading the popover

Each quota window is one row: a word, a short label, a thin bar, the percentage **remaining**, and the reset time. The most urgent row is first. The line under the title names that same window, for example `Codex · session · 12% · 14:15 reset`. A provider quota-axi marks as not set up is omitted. A provider with no current window (signed out, or nothing left to show) is a grey row with its hint, after the windows. The word is the same fact as the color, so the row is readable without color. Select **Show Yugong** to expand the scene. The menu-bar number still follows the lowest remaining percentage, and Yugong's scene follows that same window.

The color is decided in this order, from the percent and pace already in the quota-axi JSON. Nothing else is consulted.

| Word | Color | Rule |
| --- | --- | --- |
| Lasts | Green | Pace is `on_pace` or `behind`, and more than 10% remains. The window should last until it resets. |
| Tight | Amber | Pace is `ahead` and `reservePercentPoints` is greater than −15. Usage is ahead of the clock and projected to run out near the reset. |
| Short | Red | 10% or less remains, or pace is `ahead` and the reserve is −15 or lower. An `ahead` pace with no reserve is Short too. Projected to run out before the reset, or already at the floor. |
| Unknown | Grey | No usable remaining percent, or a percent whose pace is missing or `unknown`. |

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
