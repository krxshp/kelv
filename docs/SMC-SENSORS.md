# Apple Silicon SMC sensor probe

This note records headless SMC and HID checks on the Kelv baseline Mac after the 80-byte layout restore and the `flt` temperature fallback. The app was not launched. CPU display may fall back to `TfC0` on this evidence. No GPU key rename is applied.

Related issues: #36, #12. Related pull requests: #47, #48.

## Environment

| Item | Value |
| --- | --- |
| Date | 31 December 2026 |
| Mac | Apple M4 Pro, arm64 |
| macOS | 27.0 (26A428) |
| SMC layout | `SMCParamStruct` stride 80 |
| Independent source | Local IOHID temperature events for PMU `tdie` services. Used only as a probe. Not added to the app. |

`powermetrics` required a password on this Mac and was not used.

## What the inherited names do here

After the `flt` fallback, these inherited keys decoded:

| Key | Inherited name | Type | Idle reading |
| --- | --- | --- | --- |
| `TB0T` | `ENCLOSURE_BASE_0` | `flt` | about 33 C |
| `TB1T` | `ENCLOSURE_BASE_1` | `flt` | about 33 C |
| `TB2T` | `ENCLOSURE_BASE_2` | `flt` | about 33 C |
| `Ts0P` | `PALM_REST` | `flt` | about 31 C |

These inherited keys were not found: `TC0F` (`CPU_0_DIE`), `TC0P` (`CPU_0_PROXIMITY`), `TG0P` (`GPU_0_PROXIMITY`), `TM0P` (`MEM_SLOTS_PROXIMITY`). Current CPU and GPU temperature lookups still use those missing names.

`TG0H` exists as type `ioft` with size 8. The SP78 and `flt` reads both fail for that key.

An SP78-sized read of `TB0T` returns SMC result 135. A `flt` read of the same key succeeds.

## HID comparison

One idle HID sample reported PMU `tdie` values from 53.6 C to 57.7 C, average about 54.8 C. NAND CH0 was 44 C.

A later idle sample reported HID `tdie` average 55.6 C. SMC `TfC0` was 56.0 C and `TfC1` was 55.1 C.

After 20 seconds of CPU load:

| Source | Idle | Load | After cooldown |
| --- | --- | --- | --- |
| HID `tdie` average | 55.6 C | 61.1 C | 55.8 C |
| SMC `TfC0` | 56.0 C | 60.8 C | 59.1 C |
| SMC `TfC1` | 55.1 C | 58.1 C | 57.8 C |
| SMC `Tg04` | 57.8 C | 64.2 C | 62.3 C |
| SMC `Tg05` | 64.2 C | 70.6 C | 68.7 C |
| SMC `Tp09` | not recorded in that idle print | 76.0 C | 70.8 C |
| SMC `TB0T` | 33.4 C | 33.4 C | 33.4 C |
| SMC `Ts0P` | 31.3 C | 31.3 C | 31.3 C |

`TfC0` tracked the HID die average most closely in this one run. `Tp09` ran hotter than that average. Several other `flt` keys also sat in the HID band. That is not enough to rename the app CPU or GPU sensors.

`#275` keys `Tp09`, `Tp0T` and `Tp05` also moved between about 2 C, 40 C and 70 C across earlier reads. They are not mapped here.

## What this does not decide

- CPU display falls back to `TfC0` only when `CPU_0_DIE` is missing. GPU keys stay unmapped.
- HID event reads stay out of the app.
- Failed temperature reads are unavailable. The menu and status bar display `N/A` for missing readings (#13).
- One load run on one M4 Pro is not a general Apple Silicon map.
