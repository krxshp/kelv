# Current Xcode unsigned build

This note records the first successful unsigned Debug build of Kelv on current Xcode after the deployment-target and SwiftFormat fixes. It closes the remaining compile-error check for issue #10.

The inherited-tree failure is in [BASELINE.md](BASELINE.md). That capture used commit `c2d213d6db6ef3db14157255dc8e52f19bda98e4` and failed on macOS 10.15 / 11.0 deployment targets. A later probe with `MACOSX_DEPLOYMENT_TARGET=12.0` then failed in the SwiftFormat script because `SDKROOT` was the literal `macosx`.

Those two blockers were fixed separately:

- #34 / [PR #39](https://github.com/krxshp/kelv/pull/39) raised every `MACOSX_DEPLOYMENT_TARGET` to 12.0
- #35 / [PR #41](https://github.com/krxshp/kelv/pull/41) set the SwiftFormat `SDKROOT` from `xcrun --sdk macosx --show-sdk-path`

No further source or project-file change was needed for this compile.

## Environment

Recorded on 31 December 2026, before the build:

| Item | Value |
| --- | --- |
| macOS | 27.0 (26A428) |
| Architecture | Apple Silicon arm64 |
| Hardware | Apple M4 Pro |
| Xcode | 27.3 (27C47) |
| macOS SDK | 27.3 |
| Scheme and project | `eul`, `eul.xcodeproj` |
| Configuration | Debug |
| Signing | `CODE_SIGNING_ALLOWED=NO` |
| Commit | `409e9f2a45f6dec0e04f79b725418fc88239aa9d` (`Merge pull request #43 from krxshp/docs/8-audit-163`) |

`xcodebuild` was run with `nice -n 15` and `-jobs 4`. No other Xcode build was running.

## Command

```bash
nice -n 15 xcodebuild -project eul.xcodeproj -scheme eul \
  -configuration Debug -derivedDataPath /tmp/kelv-build-10 \
  -jobs 4 CODE_SIGNING_ALLOWED=NO build
```

| Field | Value |
| --- | --- |
| Started | 2026-12-31T21:26:11Z |
| Result | `BUILD SUCCEEDED` |
| Exit status | 0 |

The SwiftFormat phase ran and completed. Produced products included:

- `eul.app`, with `Contents/MacOS/eul` present
- `SharedLibrary.framework`
- `CpuWidgetExtension.appex`, `MemoryWidgetExtension.appex`, `BatteryWidgetExtension.appex` and `NetworkWidgetExtension.appex`
- `SelfUpdate.app`, copied into `eul.app` resources
- the four widget extensions, embedded in `eul.app/Contents/PlugIns`

There is no test target, so this run compiled the app and widgets only.

## Warnings that did not stop the build

These appeared in the log. They are not compile failures.

- `kIOMasterPortDefault` is deprecated in macOS 12.0 in `SMC.swift` and `IOHelper.swift`
- `NSWorkspace.open(_:options:configuration:)` is deprecated in `AutoUpdate.swift`
- SwiftUI `animation` is deprecated in several menu views
- `warning: Run script build phase 'Copy LaunchAtLogin helper' will be run during every build because it does not specify any outputs.`
- `note: Run script build phase 'SwiftFormat' will be run during every build because the option to run the script phase "Based on dependency analysis" is unchecked.`
- `note: Disabling hardened runtime with ad-hoc codesigning.` in target `SelfUpdate`
- App Intents metadata extraction was skipped because no AppIntents.framework dependency was found

## What this build does not cover

An unsigned compile is not a runtime check. The app, widgets and sensors were not launched. Menu bar UI, permission prompts, Apple Silicon SMC layout and the inherited updater were not exercised.

Inherited CI in `.github/workflows/main.yml` still selects Xcode 12.4. It was not used as the verification path for this build.
