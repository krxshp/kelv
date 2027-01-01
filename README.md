<div align="center">
  <img src="docs/assets/banner.png" alt="Kelv, a lightweight native macOS menu bar system monitor" width="100%">

  <br><br>

  <a href="https://github.com/krxshp/kelv"><img alt="Status: early development" src="https://img.shields.io/badge/status-early%20development-ff8c62?style=flat-square"></a>
  <a href="#install-and-build"><img alt="Platform: macOS" src="https://img.shields.io/badge/platform-macOS-24283b?style=flat-square&logo=apple&logoColor=white"></a>
  <img alt="Swift 5" src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&logo=swift&logoColor=white">
  <img alt="Built with SwiftUI" src="https://img.shields.io/badge/built%20with-SwiftUI-0A84FF?style=flat-square">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2ea8a0?style=flat-square"></a>
  <a href="CONTRIBUTING.md"><img alt="Contributions welcome" src="https://img.shields.io/badge/PRs-welcome-8b7cf6?style=flat-square"></a>

  <p><strong>A lightweight, native macOS menu bar system monitor. A revival of eul.</strong></p>

  <a href="#features">Features</a> ·
  <a href="#install-and-build">Install and build</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="CONTRIBUTING.md">Contributing</a> ·
  <a href="#credits-and-license">Credits</a>
</div>

## About

Kelv (short for Kelvin) keeps your Mac's vital signs one click away in the menu bar. It continues [eul](https://github.com/gao-sun/eul), the SwiftUI system monitor created by [gao-sun](https://github.com/gao-sun) and its contributors, with a focus on current macOS releases and Apple Silicon reliability.

Kelv is in active development. Core telemetry, SMC layout, CPU/GPU/memory/battery/disk/network/Bluetooth sampling, `SMAppService` launch at login, and updater safety fixes are merged and covered by unit tests. Signed releases, GUI runtime validation, widgets, and full Kelv branding are still in progress. The banner above is an illustration.

## Features

| Area | Current status |
| --- | --- |
| **CPU** | Elapsed host-tick sampling with rollover handling, explicit `N/A` states, and `TfC0` CPU temperature fallback when Intel die keys are missing |
| **Memory** | Activity Monitor style categories (`app`, `wired`, `compressed`, `cached`) with physical total and memory pressure level |
| **GPU and sensors** | 80-byte arm64 SMC layout with `flt` fallback; Apple Silicon `AGXAccelerator` GPU utilization matching (GPU temperature stays unmapped until verified) |
| **Battery** | Direct IOKit `AppleSmartBattery` reader supporting nested Apple Silicon `BatteryData`, signed power watts, and desktop Mac safety |
| **Disk and network** | Root APFS volume with Finder purgeable-inclusive free capacity; 64-bit `NET_RT_IFLIST2` sysctl network counters and off-main-thread `nettop` |
| **Bluetooth** | Off-main-thread `system_profiler` battery parsing with 30-second TTL cache (GATT-only BLE batteries are not exposed by `system_profiler`) |
| **Launch and updates** | `SMAppService` launch at login on macOS 13+; inherited `gao-sun/eul` auto-updater disabled |
| **Widgets and UI** | CPU, memory, battery, and network WidgetKit extensions (compile cleanly; signed runtime checks still pending) |

The aim is a compact, unified panel that is easy to read and uses few resources itself. Any performance comparison will be published only after measurement.

## Install and build

There is no Kelv release yet. You can build and run the headless test suite with Xcode:

```bash
git clone https://github.com/krxshp/kelv.git
cd kelv
xcodebuild -list -project eul.xcodeproj
xcodebuild -project eul.xcodeproj -scheme eul \
  -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /tmp/kelv-build -jobs 4 \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

The Xcode project, target, and executable still use the original `eul` name until branding work lands. An unsigned build compiles the app, widgets, and runs the 47 hostless unit tests in `KelvTests`. Widget loading, live menu bar UI, some hardware sensors, and signed distribution still require signed or off-device verification. The deployment target is macOS 12.0. See [docs/BUILD.md](docs/BUILD.md) for build notes.

Signed releases and a Homebrew cask are planned after the first stable version. If you want the original archived-era app release, see [eul's releases](https://github.com/gao-sun/eul/releases).

## Project layout

| Path | Contents |
| --- | --- |
| `eul/` | Main application, stores, utilities, and menu bar interface |
| `SharedLibrary/` | Shared telemetry helpers, formatting, and widget entry models |
| `Tests/` | Hostless XCTest suite (`KelvTests`) |
| `CpuWidget/`, `MemoryWidget/`, `BatteryWidget/`, `NetworkWidget/` | WidgetKit extensions |
| `SelfUpdate/` | Inherited update helper (disabled until signed Kelv releases exist) |
| `Resource/` | Assets and localizations |
| `docs/` | Development plan, build notes, sensor probes, and upstream audits |
| `eul.xcodeproj/` | Xcode project |

## Roadmap

Follow progress in [Issues](https://github.com/krxshp/kelv/issues) and [Milestones](https://github.com/krxshp/kelv/milestones).

- [x] **Baseline:** record the upstream revision, audit licenses, and capture a reproducible build.
- [ ] **Compatibility:** core macOS 12+ and Apple Silicon telemetry fixes merged and unit-tested; CI workflow update and GPU SMC key mapping remain open.
- [ ] **Stability:** shell EOF/stderr hardening, cancellable timers, `SMAppService`, and `TopStore` parsing merged; memory growth soak tests and display-change checks remain open.
- [ ] **Interface:** inherited updater disabled; unified panel polish, Kelv bundle ID, and branding remain open.
- [ ] **First release:** measure resource usage, verify widgets on a signed build, and publish a signed release.
- [ ] **Later:** adaptive polling, local history summaries, and optional diagnostic exports.

## Contributing

Bug reports, compatibility findings, translations, and pull requests are welcome. If you had an unmerged `eul` PR or want a good place to start, check out the pinned [Bring your eul PR to Kelv / ways to contribute](https://github.com/krxshp/kelv/issues/72) issue and read [CONTRIBUTING.md](CONTRIBUTING.md) for the workflow (`dev -> beta -> main`). You can also [open a new issue](https://github.com/krxshp/kelv/issues/new/choose) to report a problem or suggest an improvement.

## Credits and license

Kelv is based on **[eul](https://github.com/gao-sun/eul)** by **[gao-sun](https://github.com/gao-sun)**. Thank you to the original author and all [eul contributors](https://github.com/gao-sun/eul/graphs/contributors), as well as the upstream pull request contributors whose fixes are being integrated with preserved commit authorship.

Kelv is an independent continuation and is not affiliated with or endorsed by the original author. It is distributed under the **MIT License** (Copyright (c) 2020 gao-sun, Copyright (c) 2026 Krish Patel). See [LICENSE](LICENSE) and [NOTICE](NOTICE).
