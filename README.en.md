<p align="center"><img src="WattBar.png" width="96" alt="WattBar"></p>

# WattBar

[简体中文](README.md) · **English** · [Latest release](https://github.com/movinghorse/WattBar/releases/latest) · [MIT](LICENSE)

WattBar shows your Mac’s power draw and battery charge or discharge rate in the menu bar. Open the panel to see incoming power, the negotiated adapter rating and a 60-second chart. It samples once a second and works offline.

<p align="center">
  <img src="docs/images/charging.png" width="46%" alt="Charging: 26.8 W input, 10.6 W system load and 16.1 W net charging">
  <img src="docs/images/full.png" width="46%" alt="Fully charged: 31.6 W input, 31.6 W system load and 0 W battery power">
</p>

**Why does a 90 W adapter show only 31.6 W?** On the right, 90 W is the negotiated rating. The battery is full, so all 31.6 W goes to the system. On the left, an earlier build shows the adapter powering the Mac and charging the battery at the same time.

## Installation

For MacBooks with Apple silicon running macOS 14 or later. Sampling has been tested on an M5 Pro MacBook Pro. The app interface is in Simplified Chinese.

### Homebrew

Use the third-party tap maintained in this repository:

```sh
brew tap movinghorse/wattbar https://github.com/movinghorse/WattBar.git
brew install --cask movinghorse/wattbar/wattbar
open -a WattBar
```

Update with `brew upgrade --cask movinghorse/wattbar/wattbar`. Remove with `brew uninstall --cask movinghorse/wattbar/wattbar`. If you installed a copy manually, quit it and move it out of Applications first to avoid a conflict.

### Manual download

Download the arm64 ZIP and matching .sha256 file from [Releases](https://github.com/movinghorse/WattBar/releases). For v1.2.1, run this in the download directory:

```sh
shasum -a 256 -c WattBar-1.2.1-arm64.zip.sha256
```

After verification, unzip the archive and drag WattBar.app into Applications.

**Signing:** Homebrew and manual installation use the same ad hoc signed build. It is not signed with an Apple Developer ID or notarized. If macOS blocks it, build from source.

### Build from source

Requires Xcode 16 or later and the macOS SDK. No third-party runtime dependencies.

```sh
git clone https://github.com/movinghorse/WattBar.git
cd WattBar
sh test.sh
sh build.sh
open .build/WattBar.app
```

## Reading the panel

| Label | Meaning |
| --- | --- |
| 协商功率 | Negotiated adapter rating, not live input |
| 电源输入 | Power reaching the Mac, excluding adapter losses |
| 整机耗电 | System load, shown in blue |
| 电池净充电 / 电池放电 | Battery power in green: positive for charging, negative for discharging |
| 未充放电 | No measurable net battery flow |

Net battery power is normally input minus system load. Values are rounded separately, so they may differ by 0.1 W. The menu bar shows absolute values with 充 (charging) or 放 (discharging).

Use 收起窗口 to hide the window while monitoring continues. Click the Dock icon to reopen it. Choose 退出 to stop monitoring.

## Data and privacy

WattBar reads local AppleSmartBattery telemetry via IOKit. If input or load is unavailable, it tries the battery power field or voltage times current. Missing values appear as “—”. Sensor updates can be slower than the sampling interval. Available fields vary by hardware. These readings cannot certify a cable or replace an external power meter.

No account or network access is needed. Chart history stays in memory and resets after a long sleep.

## Development

Run `sh test.sh` to check the calculations and timer. Run `sh test.sh --window` in a desktop session to also test closing and reopening the window. Run `sh package.sh` to produce a ZIP for the host architecture and its SHA-256 checksum in `dist/`.

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md) · [MIT License © 2026 movinghorse](LICENSE)
