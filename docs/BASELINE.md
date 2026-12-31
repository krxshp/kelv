# Unsigned baseline build

This note records a headless unsigned build of the inherited eul project. It is the Kelv baseline for current macOS and Xcode. Project files were not changed for this capture.

The builds below used commit `c2d213d6db6ef3db14157255dc8e52f19bda98e4` (`Merge pull request #38 from krxshp/docs/33-development-plan`). That tree still has the original macOS 10.15 and 11.0 deployment targets. Later work on `master` raised those targets in #34. This document is the inherited-tree result, not a rebuild of a later commit.

## Environment

Recorded on 31 December 2026, before the builds:

| Item | Value |
| --- | --- |
| macOS | 27.0 (26A428) |
| Kernel | Darwin 27.0.0, `RELEASE_ARM64_T6041` |
| Architecture | Apple Silicon arm64 |
| Hardware | Apple M4 Pro, model Mac16,8 |
| Xcode | 27.3 (27C47) |
| Developer directory | `/Applications/Xcode.app/Contents/Developer` |
| macOS SDK | 27.3 (`MacOSX27.3.sdk`) |
| Swift | Apple Swift 6.4.4 (`swiftlang-6.4.4.3.6`, clang-2100.5.3.3) |
| Scheme and project | `eul`, `eul.xcodeproj` |
| Configuration | Debug |
| Signing | `CODE_SIGNING_ALLOWED=NO` |

`xcodebuild` was run with `nice -n 15` and `-jobs 4`. No other Xcode build was running during these two commands.

## Baseline command

```bash
nice -n 15 xcodebuild -project eul.xcodeproj -scheme eul \
  -configuration Debug -derivedDataPath /tmp/kelv-build-issue6 \
  -jobs 4 CODE_SIGNING_ALLOWED=NO build
```

| Field | Value |
| --- | --- |
| Commit | `c2d213d6db6ef3db14157255dc8e52f19bda98e4` |
| Started | 2026-12-31T21:22:12Z |
| Finished | 2026-12-31T21:22:13Z |
| Result | `BUILD FAILED` |
| Exit status | 65 |

Xcode 27.3 rejected every inherited deployment target before compiling sources:

```text
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 10.15, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'eul' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 10.15, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'SharedLibrary' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 10.15, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'SelfUpdate' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'CpuWidgetExtension' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'MemoryWidgetExtension' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'BatteryWidgetExtension' from project 'eul')
eul.xcodeproj: error: The macOS deployment target 'MACOSX_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target versions is 12.0 to 27.3.x. (in target 'NetworkWidgetExtension' from project 'eul')
** BUILD FAILED **
```

The failed command also printed:

```text
The following build commands failed:
	Building project eul with scheme eul and configuration Debug
(1 failure)
```

Blocking errors for this baseline command: the seven deployment-target errors above. No Swift source files were compiled.

## Probe with MACOSX_DEPLOYMENT_TARGET=12.0

A second unsigned build used the same inherited tree and overrode the deployment target on the command line. The repository was not edited.

```bash
nice -n 15 xcodebuild -project eul.xcodeproj -scheme eul \
  -configuration Debug -derivedDataPath /tmp/kelv-build-issue6-dt12 \
  -jobs 4 CODE_SIGNING_ALLOWED=NO MACOSX_DEPLOYMENT_TARGET=12.0 build
```

| Field | Value |
| --- | --- |
| Commit | `c2d213d6db6ef3db14157255dc8e52f19bda98e4` |
| Started | 2026-12-31T21:22:17Z |
| Finished | 2026-12-31T21:22:32Z |
| Result | `BUILD FAILED` |
| Exit status | 65 |

This probe passed the deployment-target check. These targets compiled and linked:

- package targets `SystemKit`, `SwiftyJSON`, `Localize_Swift` and `LaunchAtLogin`
- `SharedLibrary`
- `SelfUpdate`
- `CpuWidgetExtension`, `MemoryWidgetExtension`, `BatteryWidgetExtension` and `NetworkWidgetExtension`

The `eul` target then ran the SwiftFormat script phase and failed. The generated script still contains:

```text
cd BuildTools
SDKROOT=macosx
swift run -c release swiftformat "$SRCROOT"
```

Xcode reported:

```text
PhaseScriptExecution SwiftFormat ... (in target 'eul' from project 'eul')
error: invalid absolute path 'macosx'
** BUILD FAILED **

The following build commands failed:
	PhaseScriptExecution SwiftFormat ... (in target 'eul' from project 'eul')
	Building project eul with scheme eul and configuration Debug
(2 failures)
```

The `eul` app sources were not compiled. `eul.app` was created as a bundle skeleton, and `Contents/MacOS` was empty. This probe does not prove that the app sources compile. Further compile errors may appear after the SwiftFormat script is fixed.

An unsigned compile of the widget extensions is not a widget runtime check.

## Warnings and notes that did not stop the baseline

These appeared in the logs. They are not the blocking errors for this capture.

- `warning: Run script build phase 'Copy LaunchAtLogin helper' will be run during every build because it does not specify any outputs.`
- `note: Run script build phase 'SwiftFormat' will be run during every build because the option to run the script phase "Based on dependency analysis" is unchecked.`
- `note: Disabling hardened runtime with ad-hoc codesigning.` in target `SelfUpdate`

## What this capture does not cover

Runtime sensors, widgets and the menu bar UI were not launched. No permission prompts were tested. This note does not claim that sensor, interface or permission bugs were reproduced.

Build failure here is separate from later runtime questions. Sensor layout, missing readings, widget loading and permission behavior stay unverified until a later signed or off-device check.

Inherited CI in `.github/workflows/main.yml` still selects Xcode 12.4. It was not used as the verification path for this baseline.
