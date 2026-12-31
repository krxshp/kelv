# Existing eul forks and current user needs

This note records a read-only review of public eul forks and public issue reports. No maintainer, fork author or reporter was contacted. No issue, comment or pull request was posted to [gao-sun/eul](https://github.com/gao-sun/eul). No fork binary was launched.

Counts below were rechecked on 31 December 2026. GitHub star, fork and push values can change after that date. Author claims are labeled as claims. Verified facts come from GitHub API metadata, public git history, public release assets, Homebrew formulae data, or a local `codesign` / `stapler` inspection of a downloaded archive.

## Method

- Read [krxshp/kelv#7](https://github.com/krxshp/kelv/issues/7).
- Read upstream [issue #243](https://github.com/gao-sun/eul/issues/243) and [issue #283](https://github.com/gao-sun/eul/issues/283), plus other public open issues and open pull requests on `gao-sun/eul`.
- Listed public forks of `gao-sun/eul` by stars and by creation date.
- For each named repository, recorded GitHub license, stars, last push, default branch, tags, GitHub Releases, and a compare against upstream `master` where GitHub still has a common ancestor.
- Rechecked the Homebrew cask `eul` and the maintained alternative [Stats](https://github.com/exelban/stats).
- Downloaded two published archives into a temporary directory, compared SHA-256 where the author published one, and inspected signatures. The apps were not opened.

`pushed_at` is the last push GitHub reports for the repository. It is not always the default-branch tip date.

## Upstream baseline

| Item | Verified 31 December 2026 | Source |
| --- | --- | --- |
| Repository | [gao-sun/eul](https://github.com/gao-sun/eul), not archived, owner `gao-sun` | GitHub API |
| License | MIT | GitHub API and [LICENSE](https://github.com/gao-sun/eul/blob/master/LICENSE) |
| Stars / forks | 9,956 stars, 383 forks | GitHub API |
| Default branch tip | `b5c3bd0a5be2679ca7e22da676be5ac73e300f4a`, `Create Localizable.strings (#238)`, 7 January 2022 | GitHub API |
| Last repository push | 25 May 2024 (`pushed_at`) | GitHub API |
| Last official release | [v1.6.2](https://github.com/gao-sun/eul/releases/tag/v1.6.2), 5 August 2021 | GitHub Releases |
| Open issues listed | 69 open issues | `gh issue list --repo gao-sun/eul` |
| Open pull requests | 9, including unreleased 1.6.3 and later compatibility work | `gh pr list --repo gao-sun/eul` |

Open upstream pull requests that later forks cite or reuse:

| PR | Author | State | Title |
| --- | --- | --- | --- |
| [#241](https://github.com/gao-sun/eul/pull/241) | gao-sun | Open | v1.6.3 |
| [#273](https://github.com/gao-sun/eul/pull/273) | lydd2024 | Open | Adapt arm |
| [#275](https://github.com/gao-sun/eul/pull/275) | nastarynaz | Open | feat: Apple Silicon support + graph bar color picker |
| [#276](https://github.com/gao-sun/eul/pull/276) | kevintsli | Open | fix: Xcode 26 / macOS compatibility updates (2026) |
| [#278](https://github.com/gao-sun/eul/pull/278) | lydd2024 | Open | fixed ram increase bug and increase some function |
| [#280](https://github.com/gao-sun/eul/pull/280) | sclarkca | Open | Fix disk usage calculation and regex pattern |
| [#281](https://github.com/gao-sun/eul/pull/281) | sclarkca | Open | Fix multiple macOS compatibility bugs |
| [#282](https://github.com/gao-sun/eul/pull/282) | matthewcorven | Open | Continue PR #275 with SMAppService launch-at-login |

Those pull requests remain unmerged. Their titles and descriptions are author claims until each patch is reviewed in Kelv.

## Homebrew and Stats

The public Homebrew cask `eul` is still version **1.6.2**. The cask downloads `https://github.com/gao-sun/eul/releases/download/v1.6.2/eul.app.zip`. Formulae install events on 31 December 2026 were 47 / 141 / 1,291 over 30 / 90 / 365 days. Those figures are installs, not active users.

Sources: [formulae.brew.sh/cask/eul](https://formulae.brew.sh/cask/eul), [Casks/e/eul.rb](https://github.com/Homebrew/homebrew-cask/blob/main/Casks/e/eul.rb), [cask JSON](https://formulae.brew.sh/api/cask/eul.json).

[Stats](https://github.com/exelban/stats) remains the maintained comprehensive alternative. On 31 December 2026 it was MIT licensed, not archived, 44,376 stars, last push the same day, and latest release [v3.1.6](https://github.com/exelban/stats/releases/tag/v3.1.6) published 27 December 2026. The Homebrew cask `stats` was also 3.1.6, with 59,002 / 98,247 / 213,686 install events over 30 / 90 / 365 days.

Sources: [exelban/stats](https://github.com/exelban/stats), [formulae.brew.sh/cask/stats](https://formulae.brew.sh/cask/stats).

Upstream owner Gao Sun already pointed users at Stats in [issue #243](https://github.com/gao-sun/eul/issues/243). A later comment on that issue also linked Stats.

## Maintenance threads

### Issue #243, Seek for maintainers

[Issue #243](https://github.com/gao-sun/eul/issues/243) is still open. Gao Sun opened it on 4 March 2022. The body says Apple Silicon compatibility was unfinished, points readers to Stats, and asks for new maintainers. The issue was last updated 28 December 2026.

Public comments, in order:

1. 2022: users thanked the author and said they preferred eul, with Stats as a fallback.
2. 2024: a user noted the app had gone years without an update and still worked.
3. 27 March 2026: harryfrzz offered to maintain, naming Apple Silicon / SMC compatibility as the main blocker. That is an offer, not a transfer.
4. 17 May 2026: AlecRust posted the Stats repository URL.
5. 28 December 2026: markolofsen posted an acquisition pitch and a GitPromo escrow link. That is a public offer, not evidence of a sale.

Verified: the repository owner is still `gao-sun`, the project is not archived, and no public transfer was found.

### Issue #283, Offer to help maintain eul

[Issue #283](https://github.com/gao-sun/eul/issues/283) was opened by BEgilson on 21 November 2026 and still has no comments. The author offered collaborator access, a transfer, or a continued community fork. The issue cites pending pull requests #276, #281, #280, #278, #275 / #282 and #241.

The same comment claims a local build on an M3 Pro MacBook Pro running macOS Golden Gate 27.2.1 with Xcode 27.2, and links [BEgilson/eul `build-fix`](https://github.com/BEgilson/eul/tree/build-fix). Those hardware and OS results are author claims. Kelv did not rerun that build.

Verified on the fork:

- Default branch `master` is identical to upstream `master` (`ahead_by` 0).
- `pushed_at` is 21 November 2026, matching a push to the `build-fix` branch.
- `build-fix` is one commit ahead of `master`: `01d7ec3674`, "Fix build and launch crash on current Xcode/macOS", touching `eul.xcodeproj/project.pbxproj` and `eul/Utilities/SMC.swift`.
- 0 stars, MIT license, no GitHub Releases, no tags.

## Named forks

Star counts on the sampled active forks were 0 to 5. The highest-starred public fork on 31 December 2026 was `williamnie/eul` with 5 stars. No dominant community successor was found.

All of the repositories below report the MIT license through the GitHub API.

| Repository | Stars | Last push (`pushed_at`) | Default branch vs upstream `master` | GitHub Releases |
| --- | --- | --- | --- | --- |
| [kevintsli/eul](https://github.com/kevintsli/eul) | 2 | 25 November 2026 | 13 commits ahead | Yes: `v1.6.3-xcode26`, `v1.6.4-xcode26` |
| [williamnie/eul](https://github.com/williamnie/eul) | 5 | 25 November 2026 | 12 commits ahead | Yes: `v0.1.0`, `v1.6.4` |
| [nastarynaz/eul](https://github.com/nastarynaz/eul) | 0 | 3 April 2026 | 14 commits ahead | None |
| [matthewcorven/eul](https://github.com/matthewcorven/eul) | 0 | 18 June 2026 | default `master` identical | None on this fork. Inherited upstream tags remain |
| [BEgilson/eul](https://github.com/BEgilson/eul) | 0 | 21 November 2026 | default `master` identical | None |
| [ronsingler/eul](https://github.com/ronsingler/eul) | 0 | 27 October 2026 | 26 commits ahead | Yes: `v1.7.0` |
| [20suiWXJB/eul](https://github.com/20suiWXJB/eul) | 1 | 14 December 2026 | 16 commits ahead | Yes: `v1.6.3`, `v1.6.4`, `v1.6.6`, `v1.6.8` |
| [sclarkca/eul](https://github.com/sclarkca/eul) | 0 | 16 May 2026 | 5 commits ahead | Yes: `v1.6.3` |
| [chrsomle/eul](https://github.com/chrsomle/eul) | 2 | 21 June 2026 | 27 commits ahead | No GitHub Release. Tag `v2.0.0` exists |

### kevintsli/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 2 stars, last push 25 November 2026.
- Default branch `master` is 13 commits ahead of upstream `master`.
- Published [v1.6.3-xcode26](https://github.com/kevintsli/eul/releases/tag/v1.6.3-xcode26) on 11 April 2026 and [v1.6.4-xcode26](https://github.com/kevintsli/eul/releases/tag/v1.6.4-xcode26) on 25 November 2026. Both attach `eul.app.zip`.
- The downloaded v1.6.4 archive SHA-256 matched the value published in the release notes: `5e5b199cdf5676031cc6ac409be5c8850f04c7984bbac4e6cf2173abfe583603`.
- `codesign` reported an ad-hoc signature, universal `x86_64` and `arm64`, identifier `com.gaosun.eul`.

Author claims, not independently rerun here:

- README and release notes describe this as an actively maintained compatibility fork.
- v1.6.3 claims Xcode 26 / `SDKROOT` / SwiftFormat sandbox fixes, Bluetooth modernization and widget entitlement updates.
- v1.6.4 claims macOS 12 as the minimum, a Network block crash fix, background Bluetooth listing, `kIOMainPortDefault`, and restoration of app group `com.gaosun.eul.shared`.
- Release notes say the build is not notarized, widgets were not tested, and some Bluetooth LE GATT battery devices no longer show a percentage.
- Release notes thank BEgilson for review and testing on macOS Golden Gate 27.2.1 with Xcode 27.2.

This is the same author as open upstream [PR #276](https://github.com/gao-sun/eul/pull/276).

### williamnie/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 5 stars, 1 fork, last push 25 November 2026.
- Default branch `master` is 12 commits ahead of upstream `master`.
- Published [v0.1.0](https://github.com/williamnie/eul/releases/tag/v0.1.0) on 30 January 2026 with `eul-app.zip`, and [v1.6.4](https://github.com/williamnie/eul/releases/tag/v1.6.4) on 25 November 2026 with `eul.app.zip`.
- The default-branch README still matches the upstream README, including Homebrew and App Store install text that points at original eul.

Author claims:

- v0.1.0 notes say the release fixes missing M-series CPU temperature and GPU information.
- v1.6.4 notes claim a CPU 100% / crash fix using native `sysctl` / `SCDynamicStore` / `proc_pidpath`, overflow and force-unwrap crash fixes, a Bluetooth battery module, and an update feed pointed at `williamnie/eul`.
- On [issue #260](https://github.com/gao-sun/eul/issues/260), williamnie wrote on 29 January 2026 that the temperature bug was fixed in this fork. That is a public claim, not a Kelv measurement.

Commit history on `master` includes Apple Silicon SMC size, `flt` temperature format, GPU detection, a later CPU 100% fix, and the 1.6.4 bump. Those commit subjects are the author's labels.

### nastarynaz/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 0 stars, last push 3 April 2026.
- Default branch `master` is 14 commits ahead of upstream `master`.
- No GitHub Releases and no tags.
- Recent commits include the earlier williamnie Apple Silicon commits, then graph bar color work, Apple Silicon fixes, and removal of a `.claude` directory.
- The default-branch README is still the upstream README.

Author claim: this is the source of open upstream [PR #275](https://github.com/gao-sun/eul/pull/275), titled Apple Silicon support plus a graph bar color picker.

### matthewcorven/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 0 stars, created and last pushed 18 June 2026.
- Default branch `master` is identical to upstream `master`.
- No GitHub Releases on this fork. Tags are the inherited upstream tags through `v1.6.2`.
- Branch [`matthewcorven/pr275-smappservice-mainapp`](https://github.com/matthewcorven/eul/tree/matthewcorven/pr275-smappservice-mainapp) is 15 commits ahead of `master`. Its tip commit is `9913384900`, "Replace LaunchAtLogin with SMAppService". Earlier commits on that branch match the nastarynaz history.

Author claim: this branch is the source of open upstream [PR #282](https://github.com/gao-sun/eul/pull/282), "Continue PR #275 with SMAppService launch-at-login".

### BEgilson/eul

Covered with [issue #283](https://github.com/gao-sun/eul/issues/283) above. Default `master` has no later commits. Compatibility work, if present, is on `build-fix`.

### ronsingler/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 0 stars, last push 27 October 2026.
- Repository description: "macOS status monitoring app for M series Macs."
- Default branch `master` is 26 commits ahead of upstream `master`.
- Published [v1.7.0](https://github.com/ronsingler/eul/releases/tag/v1.7.0) on 27 October 2026 with `eul.app.zip`. The GitHub release body is empty.
- The downloaded v1.7.0 app is a universal `x86_64` / `arm64` bundle, identifier `com.gaosun.eul`.
- `codesign` reported `Developer ID Application: Ron Singler (5K924E4K29)`, hardened runtime, and a stapled notarization ticket. `stapler validate` succeeded.

Author claims in the README, not independently rerun here:

- Apple Silicon CPU, GPU and memory temperatures, Apple GPU display, P/E core split, system power, memory pressure, battery capacity / temperature / charge rate.
- Minimum macOS 12, tested on a MacBook Air with M2.
- Signed and notarized, with updates from this fork.
- Homebrew and the App Store still install original eul.

The signing and notarization inspection supports the signed-and-notarized claim for the downloaded v1.7.0 archive. Sensor and UI claims were not runtime-tested.

### 20suiWXJB/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 1 star, last push 14 December 2026. This is the most recently pushed named compatibility fork in this sample.
- Default branch `master` is 16 commits ahead of upstream `master`.
- Published DMG releases: [v1.6.3](https://github.com/20suiWXJB/eul/releases/tag/v1.6.3) and [v1.6.4](https://github.com/20suiWXJB/eul/releases/tag/v1.6.4) on 6 November 2026, then [v1.6.6](https://github.com/20suiWXJB/eul/releases/tag/v1.6.6) and [v1.6.8](https://github.com/20suiWXJB/eul/releases/tag/v1.6.8) on 14 December 2026. Each attaches a `.dmg` and a `.dmg.sha256`.
- Commit `b646323fa48e` is labeled "发布 1.6.5" on 9 November 2026. No `v1.6.5` GitHub Release was listed.

Author claims in the rewritten README and 1.6.8 notes:

- macOS 12 or later, Apple Silicon and Intel.
- Ad-hoc signed, not notarized. Same app identifier as original eul, so installing replaces the original.
- Hardware testing covered Apple M4 Pro, not every Mac.
- Liquid Glass panel on macOS 26 and later, widget stale-data states, launch at login still described as a preference.
- 1.6.8 notes claim panel, widget refresh and corner drawing fixes.

Kelv did not download or launch the DMG.

### sclarkca/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 0 stars, last push 16 May 2026.
- Default branch `master` is 5 commits ahead of upstream `master`.
- Published [v1.6.3](https://github.com/sclarkca/eul/releases/tag/v1.6.3) on 16 May 2026 with `eul-1.6.3.zip`.
- Commit subjects on `master`: disk usage and regex, macOS compatibility bugs, network stats showing 0, `nettop` instead of `netstat`, and a v1.6.3 bump.
- Branches `fix/disk-usage-regex` and `fix/macos-compatibility-bugs` exist. The default-branch README is still the upstream README.

Author claims in the v1.6.3 release notes: network zero-rate fix, physical interface filter, APFS disk usage, memory process list parsing, widget dark mode, appearance switching, status bar visibility, Xcode 16 SwiftFormat path, and update URL pointed at `sclarkca/eul`.

This is the same author as open upstream [PR #280](https://github.com/gao-sun/eul/pull/280) and [PR #281](https://github.com/gao-sun/eul/pull/281).

### chrsomle/eul

Verified:

- Fork of `gao-sun/eul`, MIT, 2 stars, last push 21 June 2026.
- Default branch `master` is 27 commits ahead of upstream `master`.
- Tag `v2.0.0` exists. `gh release list` returned no GitHub Releases.
- README title is "eul 2.0" and links a download of `eul.app.zip` from "the latest release". Because no GitHub Release was listed, that download path is unverified.
- Commit subjects include an Xcode 26 revival branch, panel redesign, disk free-space fix, fan helper signing, and a Clean Mode overlay.

Author claims:

- Redesigned glanceable strip and investigation panel, health coloring, privileged fan control, syscall sampling, and a 23-language UI.
- App minimum macOS 10.15 in the README, widgets on Big Sur, fan control on macOS 13 with a signed build.
- Release build described as development-signed, not notarized.

This fork has moved past a small compatibility patch set. It is still named `eul` and still lives in a GitHub fork of `gao-sun/eul`. Treat the fan-control helper and redesign as a wider product change, and do not copy that code without a license and scope review.

## Further products named eul2

These two repositories are GitHub forks of `gao-sun/eul` and still report the MIT license, but they look like further products rather than small compatibility forks.

| Repository | Stars | Last push | License | Releases | Relationship to upstream `master` |
| --- | --- | --- | --- | --- | --- |
| [wendyeq/eul2](https://github.com/wendyeq/eul2) | 3 | 10 November 2026 | MIT | Yes: `v2.0.0` through `v2.2.4` | GitHub compare reported no common ancestor |
| [husterWL/eul2](https://github.com/husterWL/eul2) | 1 | 18 November 2026 | MIT | Yes: `v2.2.2`, `v2.2.4` | 3 commits ahead of upstream `master` |

### wendyeq/eul2

Verified:

- Created 17 September 2026 as a fork of `gao-sun/eul`.
- Published `eul2.app.zip` releases, latest listed [v2.2.4](https://github.com/wendyeq/eul2/releases/tag/v2.2.4) on 8 October 2026.
- Default-branch commits after the 2.2.4 release mention MCP timeouts, Codex CLI paths, Cursor token handling and a later merge. Those subjects show continued work after the last listed release.
- A LICENSE file is present.

Author claims in the README and 2.2.4 notes:

- Apple Silicon only, macOS 13+, bundle ID `com.wendyeq.eul2`, app name `eul2.app`.
- Sensors, widgets, Bluetooth, disk rates, memory pressure.
- Later versions add quota pages for Cursor / Grok / Codex / Antigravity and an MCP hub.
- 2.2.4 claims an IOReport memory-growth fix and ad-hoc signing without notarization.

The quota and MCP features are outside original eul. Do not copy this tree into Kelv without a license and scope review.

### husterWL/eul2

Verified:

- Created 22 September 2026 as a fork of `gao-sun/eul`.
- Published [v2.2.2](https://github.com/husterWL/eul2/releases/tag/v2.2.2) on 22 September 2026 and [v2.2.4](https://github.com/husterWL/eul2/releases/tag/v2.2.4) on 18 November 2026.
- Default branch is 3 commits ahead of upstream `master`, ending at `19e1544452`, "v2.2.4: security & correctness fixes, perf optimization, PanelView split, Swift 6".
- README title is "eul 2.2" and reuses the same glanceable-panel / health-engine / fan-control design language as `chrsomle/eul`.
- A LICENSE file is present.

Author claims include syscall sampling, unavailable-sensor handling, fan control, macOS 12 minimum, and Xcode 27 verification. Those runtime and toolchain claims were not rerun here.

This repository has moved beyond a small compatibility fork. Treat it as a further product.

## Other public forks sampled

These were not in the required list. They show that 2026 activity is spread across several small forks.

| Repository | Stars | Last push | Notes |
| --- | --- | --- | --- |
| [lydd2024/eul](https://github.com/lydd2024/eul) | 0 | 23 April 2026 | 18 commits ahead. No releases. Source of open PRs #273 and #278. |
| [micofwuming/eul](https://github.com/micofwuming/eul) | 0 | 18 November 2026 | 23 commits ahead. Releases `v1.6.3` and `v1.6.4`. Notes claim a default-route network fix and ad-hoc signing. |
| [miaoweiwei/eul](https://github.com/miaoweiwei/eul) | 0 | 5 August 2026 | 3 commits ahead. Release `v1.7.0`. Author commented on #260 that this fork solves missing CPU temperature. |
| [choyshaowei/eul](https://github.com/choyshaowei/eul) | 0 | 10 September 2026 | Default `master` identical to upstream. Branch `rebuild-macos-27-arm64` has a SwiftFormat fix and a commit "rebrand eul as Vela". |
| [StoneOlo/eul](https://github.com/StoneOlo/eul) | 0 | 18 July 2026 | 5 commits ahead. Includes upstream 1.6.3 commits. No releases. |
| [NeoVertex1/eul](https://github.com/NeoVertex1/eul) | 4 | 25 May 2024 | High star count among forks, but last push matches the old upstream `pushed_at`. Not an active 2026 revival. |

A newest-fork sample also included many 2026 forks whose default branch still matches the 2022 or 2024 upstream tip. Creating a fork is not the same as publishing compatibility work.

## Current user needs

These are public reports, not reproduced Kelv bugs. Issue titles and comments are reporter claims.

### Still-open reports with later activity

| Need | Public reports | Later public activity |
| --- | --- | --- |
| Apple Silicon CPU temperature missing or `N/A` | [#213](https://github.com/gao-sun/eul/issues/213), [#244](https://github.com/gao-sun/eul/issues/244), [#260](https://github.com/gao-sun/eul/issues/260) | #260 updated 4 September 2026. Fork authors posted download links. No upstream fix merged. |
| High CPU use | [#87](https://github.com/gao-sun/eul/issues/87), [#240](https://github.com/gao-sun/eul/issues/240), [#245](https://github.com/gao-sun/eul/issues/245), [#248](https://github.com/gao-sun/eul/issues/248) | #87 updated 30 January 2026. A reporter said they deleted eul after high CPU use. |
| Network stats stuck at zero or wrong | [#263](https://github.com/gao-sun/eul/issues/263), [#226](https://github.com/gao-sun/eul/issues/226) | #263 comments distinguish App Store eul from GitHub 1.6.2. sclarkca later published a `nettop` change. |
| Widgets blank or stale | [#253](https://github.com/gao-sun/eul/issues/253), [#264](https://github.com/gao-sun/eul/issues/264) | #264 updated 9 June 2026. bosh-code claimed Full Disk Access made widgets work for them. That workaround is unverified. |
| Disk usage disagrees with Finder | [#250](https://github.com/gao-sun/eul/issues/250), older [#182](https://github.com/gao-sun/eul/issues/182) | sclarkca published an APFS-oriented disk change. |
| Menu bar items hidden on current macOS | [#149](https://github.com/gao-sun/eul/issues/149), [#271](https://github.com/gao-sun/eul/issues/271) | #271 was opened 5 February 2026 on macOS 26.2. williamnie asked the reporter to try that fork. |
| Battery health looks inverted | [#249](https://github.com/gao-sun/eul/issues/249) | Comment in January 2025. Related later fork notes mention AppleSmartBattery capacity changes. |
| Memory figures look wrong | [#256](https://github.com/gao-sun/eul/issues/256), [#227](https://github.com/gao-sun/eul/issues/227) | Still open, little later discussion. |
| Launch at login | Closed [#247](https://github.com/gao-sun/eul/issues/247) | Reporter on 1.6.2 / macOS 12.4 / M1, later "same problem" on an M3 MacBook Air. Closed 29 April 2024. A 2024 comment said the reporter used Stats instead. |

### Other still-open requests

Public open issues also still ask for per-core CPU usage ([#235](https://github.com/gao-sun/eul/issues/235)), fan control ([#234](https://github.com/gao-sun/eul/issues/234)), Bluetooth battery in the menu bar ([#205](https://github.com/gao-sun/eul/issues/205)), swap display ([#190](https://github.com/gao-sun/eul/issues/190)), and the unfinished [v1.7 checklist](https://github.com/gao-sun/eul/issues/212). Some forks have started those items. None of that work has landed upstream.

### What users appear to want

From the public threads, the unmet needs cluster as:

1. A current build that launches on present macOS and Xcode.
2. Apple Silicon temperatures and GPU readings that are not `N/A`.
3. Lower idle CPU use.
4. Working widgets, network rates, disk capacity and menu bar visibility.
5. Launch at login that still works on current macOS.
6. A maintained download that is not the 2021 Homebrew or App Store build.

Several forks now publish their own binaries. Star counts stay tiny, and no fork has become the clear public successor.

## Implications for Kelv

- Keep Stats as the maintained comprehensive alternative. Homebrew `eul` still installs original 1.6.2.
- Credit fork and pull request authors if Kelv later reuses their compatibility patches. Do not merge overlapping forks wholesale.
- Prefer small, reviewed compatibility changes over copying redesigned products.
- Do not copy `wendyeq/eul2` or `husterWL/eul2` without a license and scope review. `chrsomle/eul` also needs that review because it adds fan control and a redesign.
- Reproduce temperature, CPU, widget, network, disk and login claims before stating them as Kelv facts.
- If a healthy public revival becomes the clear community home, collaborate rather than compete.

## Limits of this review

- No GUI run, no sensor read, no widget check, and no launch of any fork build.
- `codesign` and `stapler` were used only on the downloaded kevintsli v1.6.4 and ronsingler v1.7.0 archives.
- GitHub star counts are not user counts.
- A published release proves that files were uploaded. It does not prove the author's feature list.
- Forks can add commits after this note. Recheck before relying on a specific branch tip.
