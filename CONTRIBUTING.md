# Contributing to Kelv

Thanks for your interest in contributing to Kelv. Bug reports, macOS and Apple Silicon compatibility notes, fixes, tests, documentation improvements, and translations are all welcome.

## Ways to contribute

- **Bug reports:** Open an issue with clear steps to reproduce, expected behavior, actual behavior, and your macOS version, Xcode version, and Mac model.
- **Compatibility reports:** Share headless probe results or runtime observations across macOS releases and Apple Silicon or Intel Macs.
- **Code and tests:** Pick an open issue (or open a small new one) and submit a focused pull request with unit tests where practical.
- **Documentation and translations:** Clarify setup instructions, sensor notes, or localized strings.

Please file issues and pull requests in [krxshp/kelv](https://github.com/krxshp/kelv/issues), not in the original `gao-sun/eul` repository.

## Prerequisites

- macOS 12.0 or later
- Xcode (tested with Xcode 27.3 on Apple Silicon)
- SwiftFormat (available via the `BuildTools/` Swift package)

## Local development

Clone the repository and run the headless unsigned build and test suite:

```bash
git clone https://github.com/krxshp/kelv.git
cd kelv

xcodebuild -project eul.xcodeproj -scheme eul \
  -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /tmp/kelv-build -jobs 4 \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

Check formatting before opening a pull request:

```bash
cd BuildTools
swift run -c release swiftformat .. --lint
```

Keep Xcode builds to `-jobs 4` or fewer and run one build at a time. Note that an unsigned build proves compilation and unit tests, not WidgetKit loading, signing, or live menu bar UI behavior.

## Branch flow

Long-lived branches are `main`, `beta`, and `dev`. `main` is the default branch.

- Start feature and fix branches from the latest `dev` (for example, `fix/12-cpu-sensor`).
- Open pull requests targeting `dev`.
- `dev` promotes to `beta` by pull request.
- `beta` promotes to `main` by pull request.
- `main`, `beta`, and `dev` are protected. Do not force-push or delete them.

## Issue and pull request guidelines

1. Work on one focused, reviewable change per issue and pull request.
2. Keep commits small and descriptive. Push regularly.
3. Reference the issue in the pull request description with `Closes #N`.
4. List what changed, how you verified it, and the macOS version, Xcode version, and hardware used.
5. Add screenshots for user interface changes when available.
6. Document any known limitations, especially around unsigned builds or untested hardware.
7. Never commit secrets, certificates, credentials, or personal information (such as local IP addresses, Bluetooth MAC addresses, or personal device names).

## Reusing upstream or fork patches

Kelv builds on [gao-sun/eul](https://github.com/gao-sun/eul) and community pull requests. When reusing work from another fork or pull request:

- Verify the license permits reuse before copying code or assets.
- Preserve the original human commit authorship (`git commit --author="Name <email>"`) when directly reusing a patch.
- Link the original pull request or commit and credit the author in the pull request description.
- Review and test the change independently before merging.

## Code of conduct

Keep discussions constructive, respectful, and focused on the software and its users. Help new contributors get oriented and welcome clear technical feedback.

## Licensing

By contributing to Kelv, you agree that your contributions are licensed under the repository's [MIT License](LICENSE). Preserve existing copyright notices and [NOTICE](NOTICE).
