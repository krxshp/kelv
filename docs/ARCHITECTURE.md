# Architecture and license inventory

This note records the inherited eul baseline that Kelv currently builds on. It is an inventory of the repository as it stands, not a rewrite plan. Facts below come from `LICENSE`, `NOTICE`, the Xcode project, Swift package pins, vendored sources, app code and CI files.

## Upstream pin and Kelv notices

Kelv is an unofficial continuation of [gao-sun/eul](https://github.com/gao-sun/eul).

| Item | Value |
| --- | --- |
| Upstream pin | `b5c3bd0a5be2679ca7e22da676be5ac73e300f4a` (`Create Localizable.strings (#238)`) |
| App license | MIT, Copyright (c) 2020 gao-sun, preserved in [LICENSE](../LICENSE) |
| Continuation notice | [NOTICE](../NOTICE) records the pin, the original MIT license, and that Kelv is not endorsed by the original author |

The Xcode project, scheme, targets and executable still use the original `eul` name. The inherited bundle identifier is `com.gaosun.eul`, marketing version `1.6.2`, and `CURRENT_PROJECT_VERSION` `52` on the app and widgets.

## Xcode targets, schemes and build phases

Project: `eul.xcodeproj`. Shared scheme: `eul.xcscheme`. That scheme builds `eul.app`. Its `TestAction` has an empty `Testables` list.

All seven native targets currently set `MACOSX_DEPLOYMENT_TARGET` to `12.0`. Swift language version is `5.0`. The project last upgrade check is Xcode 12.2 (`LastUpgradeCheck = 1220`).

| Target | Product | Role |
| --- | --- | --- |
| `SharedLibrary` | `SharedLibrary.framework` | Shared telemetry entries, app-group container, widget helpers |
| `eul` | `eul.app` | Menu bar app, stores, status item, preferences |
| `CpuWidgetExtension` | `CpuWidgetExtension.appex` | WidgetKit CPU widget |
| `MemoryWidgetExtension` | `MemoryWidgetExtension.appex` | WidgetKit memory widget |
| `BatteryWidgetExtension` | `BatteryWidgetExtension.appex` | WidgetKit battery widget |
| `NetworkWidgetExtension` | `NetworkWidgetExtension.appex` | WidgetKit network widget |
| `SelfUpdate` | `SelfUpdate.app` | Helper copied into `eul.app` resources for the inherited updater |

`eul` depends on `SharedLibrary`, the four widget extensions and `SelfUpdate`. Each widget extension depends on `SharedLibrary` and embeds that framework. `eul` embeds `SharedLibrary.framework` and the four `.appex` products. `SelfUpdate.app` is copied into the app resources.

`eul` build phases, in order:

1. SwiftFormat script: `cd BuildTools`, then `SDKROOT=$(xcrun --sdk macosx --show-sdk-path) swift run -c release swiftformat "$SRCROOT"`
2. Sources
3. Frameworks (`Localize_Swift`, `SwiftyJSON`, `LaunchAtLogin`, `SystemKit`, `SharedLibrary`)
4. Resources, including `SelfUpdate.app`
5. CopyFiles (empty)
6. Embed Frameworks
7. Copy LaunchAtLogin helper: `"${BUILT_PRODUCTS_DIR}/LaunchAtLogin_LaunchAtLogin.bundle/Contents/Resources/copy-helper-swiftpm.sh"`
8. Embed App Extensions

`SharedLibrary` phases are Headers, Sources, Frameworks and Resources. Each widget phase list is Sources, Frameworks, Resources and Embed Frameworks. Widget frameworks are WidgetKit, SwiftUI, `SharedLibrary` and `Localize_Swift`. `CpuWidgetExtension` also links `SwiftyJSON`.

`BuildTools/` is a separate Swift package used only to run SwiftFormat `0.48.4` from `nicklockwood/SwiftFormat` (MIT). It is not an Xcode target.

The app is an `LSUIElement` agent. Preferences live in a titled window hosted from `AppDelegate`. The status item is created by `StatusBarItem` and hosted SwiftUI views.

## Signing assumptions

Inherited signing is automatic. `eul`, `SharedLibrary` and the four widgets set development team `M8G2RFZVFV`. `eul` and the widgets use `Apple Development` and enable the hardened runtime. `SharedLibrary` leaves `CODE_SIGN_IDENTITY` empty. `SelfUpdate` uses automatic style and the hardened runtime, with no development team in the project file.

Entitlements:

- `eul/eul.entitlements` requests app group `com.gaosun.eul.shared`
- each widget entitlements file enables the app sandbox and the same app group
- `SelfUpdate/SelfUpdate.entitlements` is an empty dictionary

`SharedLibrary/Utilities/Container.swift` opens `UserDefaults(suiteName: "com.gaosun.eul.shared")`. Unsigned local builds can be used to compile. Widgets and app-group sharing still assume a signed build that can use that group. Do not commit signing secrets.

## Swift package dependencies

App packages are declared in `eul.xcodeproj` and pinned in `eul.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`. Requirements are up-to-next-major from the versions below.

| Package | Product | Version | Revision | License at that revision |
| --- | --- | --- | --- | --- |
| [gao-sun/SystemKit](https://github.com/gao-sun/SystemKit) | `SystemKit` | 0.0.12 | `60fbc2e3ccb54850046703d4e32ab6ecccbaf046` | MIT. The pinned `LICENSE` and `System.swift` / `Battery.swift` headers carry Copyright (C) 2014-2017 beltex |
| [SwiftyJSON/SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON) | `SwiftyJSON` | 5.0.0 | `2b6054efa051565954e1d2b9da831680026cd768` | MIT, Copyright (c) 2017 Ruoyu Fu |
| [marmelroy/Localize-Swift](https://github.com/marmelroy/Localize-Swift) | `Localize_Swift` | 3.1.0 | `f2d0c6d790b8af64ae54377ad93494e8d3e46b17` | MIT, Copyright (c) 2015 Roy Marmelstein |
| [sindresorhus/LaunchAtLogin](https://github.com/sindresorhus/LaunchAtLogin) | `LaunchAtLogin` | 4.0.0 | `0f39982b9d6993eef253b81219d3c39ba1e680f3` | MIT, Copyright (c) Sindre Sorhus |

Where they are used in this tree:

- `SystemKit`: `Info.system`, CPU, memory, battery and process-top stores
- `SwiftyJSON`: preference and component stores, several schemas, `SmcControl`
- `Localize_Swift`: app strings and each widget
- `LaunchAtLogin`: `Preference.GeneralView` and the helper copy script

Keep the original copyright notices with any redistributed copy.

## Vendored SMC.swift

`eul/Utilities/SMC.swift` is a vendored copy of [beltex/SMCKit](https://github.com/beltex/SMCKit). The file keeps the SMCKit MIT header:

```text
The MIT License
Copyright (C) 2014-2017  beltex <https://beltex.github.io>
```

Keep that copyright notice. `SMCKit.open()` matches the `AppleSMC` IOKit service. `SmcControl` calls `SMCKit.open()`, `allKnownTemperatureSensors()`, `fanCount()`, `temperature(_:unit:)`, fan speed readers and `SMCKit.close()`. Failed temperature reads currently store `0`. `SMCParamStruct` documents that the size must be 80 bytes. `SMCKeyInfoData.dataSize` is `UInt32` so the struct stays 80 bytes on arm64, where `IOByteCount` is 8 bytes.

## Call flow

Refresh is notification driven.

1. `AppDelegate.applicationDidFinishLaunching` creates the preferences window, calls `SmcControl.shared.subscribe()`, checks status-item visibility and calls `wakeUp()`.
2. `wakeUp()` starts `refreshSMCRepeatedly()`, `refreshNetworkRepeatedly()` and `checkUpdateRepeatedly()`.
3. The SMC loop posts `.SMCShouldRefresh` every `preferenceStore.smcRefreshRate` seconds (default 3). `SmcControl.refresh()` updates sensors and fans, then posts `.StoreShouldRefresh`.
4. Stores that observe `.StoreShouldRefresh` are `CpuStore`, `MemoryStore`, `GpuStore`, `BatteryStore`, `DiskStore` and `FanStore`.
5. The network loop posts `.NetworkShouldRefresh` every `preferenceStore.networkRefreshRate` seconds. `NetworkStore` observes that name.
6. Sleep sets `isSleeping`. The next scheduled callback then returns without posting. Wake calls `wakeUp()` again.
7. `SharedStore` holds the observable stores and injects them into SwiftUI through `withGlobalEnvironmentObjects()`.
8. `StatusBarView` reads the active `EulComponent` views. `StatusMenuView` reads the active `EulMenuComponent` blocks.
9. CPU, memory, battery and network stores write `SharedEntry` values through `Container` and ask `WidgetCenter` to reload the matching widget kind. `PreferenceStore` writes `PreferenceEntry` and reloads all timelines.

```text
AppDelegate timers
    |-- .SMCShouldRefresh --> SmcControl (SMC.swift / AppleSMC)
    |                           |
    |                           +--> .StoreShouldRefresh --> stores
    |-- .NetworkShouldRefresh --> NetworkStore
    |-- hourly update check --> PreferenceStore / AutoUpdate
                                      |
stores (Cpu, Memory, Gpu, Battery, Disk, Fan, Network, Bluetooth, Top, NetworkTop)
    |
    +--> StatusBarView and StatusMenuView
    +--> LineChart history, suffix-bounded by LineChart.defaultMaxPointCount (10)
    +--> App Group UserDefaults com.gaosun.eul.shared --> WidgetKit
```

Telemetry sources observed in code:

| Area | Source in this tree |
| --- | --- |
| CPU | `Info.system.usageCPU()` plus SystemKit core, uptime, thermal and load-average helpers. Temperature comes from `SmcControl` sensors named `CPU_0_DIE` or `CPU_0_PROXIMITY` |
| Memory | SystemKit `System.memoryUsage()`. Used memory is app + wired + compressed. Temperature uses `MEM_SLOTS_PROXIMITY` |
| GPU | `GPU.getGPUs()` runs `system_profiler SPDisplaysDataType -xml`. `GPU.getInfo()` reads IOKit `kIOAcceleratorClassName` performance statistics and can fall back to `GPU_0_PROXIMITY` |
| Fans | `SmcControl` fan list from SMCKit |
| Battery | `Info.Battery` from IOKit power sources, plus SystemKit `Battery` |
| Disk | `FileManager` listing of `/Volumes`, skipping names that start with `.` or contain `com.apple` |
| Network | `networksetup -listnetworkserviceorder`, `ifconfig`, and `netstat -bI`. Column splitting uses `splittedByWhitespace`, whose regular expression is the literal pattern `/ +/g` |
| Bluetooth | `BluetoothMenuBlockView.onAppear` calls `BluetoothStore.fetch()`, which reads paired IOBluetooth devices, `/Library/Preferences/com.apple.bluetooth.plist` and CoreBluetooth battery characteristics |
| CPU / RAM top | `TopStore` starts `top` pipes while the menu is open and the matching preference is on |
| Network top | `NetworkTopStore` runs `nettop -L 1 -P -x -J bytes_in,bytes_out` on a timer while the menu is open |
| Login item | LaunchAtLogin helper copied by the `eul` build phase |
| Updates | `PreferenceStore.checkUpdate()` queries `https://api.github.com/repos/gao-sun/eul/releases/latest`. Auto update downloads `https://github.com/gao-sun/eul/releases/latest/download/eul.app.zip` and launches `SelfUpdate.app` |

Widgets read the app group through `StandardProvider` and `Container.get`. `SharedWidgetEntry.isValid` is true only when the entry is not marked outdated and is less than 3 seconds old. Each widget uses `StaticConfiguration` and the `.systemSmall` family. Kinds are `CpuWidget`, `MemoryWidget`, `BatteryWidget` and `NetworkWidget`.

App preferences and component configuration use `UserDefaults.standard`. Only the widget payloads use the shared suite.

## CI

`.github/workflows/main.yml` still targets Xcode 12.4. On push or pull request to `master` it checks out with `actions/checkout@v1`, caches `.build` with `actions/cache@v2`, installs `xcpretty`, lints with SwiftFormat from `BuildTools`, switches to `/Applications/Xcode_12.4.app`, then runs an unsigned `xcodebuild` of scheme `eul`.

`.github/workflows/pr-label.yml` only maintains pull request labels.

That CI file is the inherited workflow. It is not a current Xcode verification path.

## Tests

There is no test target in `eul.xcodeproj`. The shared `eul` scheme has no testables. No `XCTest` sources are present in this repository.
