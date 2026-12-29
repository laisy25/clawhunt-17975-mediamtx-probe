# Raw evidence

All runs used Harbor 0.31.0, rootless Docker 29.1.3, Go 1.27.5, 2 CPUs,
2048 MB, the task's `environment/docker-compose.yaml`
(`services.main.network_mode: none`), and the base image pinned in the
Dockerfile.

## Harbor oracle

- Started: 2026-12-29T16:39:42Z; finished: 2026-12-29T16:41:18Z.
- Command: `harbor run -p harbor -a oracle`
- Reward: **1.0**
- Hidden tests: pass (`test_rc=0`).
- Benchmark (pristine base → candidate):
  - `fmp4/full`: 184,440,195 ns/op → 57,365,967 ns/op (0.311×)
  - `mp4/full`: 178,206,136 ns/op → 55,607,382 ns/op (0.312×)
  - `fmp4/full` B/op: 26,914,248 → 17,528,888 (0.651×)
  - `mp4/full` B/op: 21,799,523 → 12,395,467 (0.569×)
- Gates: `ns/op <= 0.60×`, `B/op <= 0.80×` on both full cases.
- Network: `lo` only (`network_isolated=1`).
- Files: `oracle/summary.txt`, `oracle/summary.json`,
  `oracle/tests.log`, `oracle/base-bench.log`, `oracle/cand-bench.log`,
  `oracle/reward.txt`, `oracle/test-stdout.txt`.

## Harbor nop

- Started: 2026-12-29T16:43:17Z; finished: 2026-12-29T16:44:45Z.
- Command: `harbor run -p harbor -a nop`
- Reward: **0.0**
- Hidden tests: fail (`test_rc=1`); failures include
  `TestOnGetRecordingPartLayout`, `TestSegmentFMP4MuxPartsSampleBoundsAtCutoff`
  and `TestSegmentFMP4MuxPartsZeroSampleSize`.
- Benchmark: `fmp4/full` 179,327,098 → 197,912,839 ns/op (1.104×),
  `mp4/full` 188,088,594 → 188,531,092 ns/op (1.002×); B/op ratios
  1.0004 and 1.0000. Not modified = no improvement.
- Network: `lo` only.
- Files: `nop/summary.txt`, `nop/summary.json`, `nop/tests.log`,
  `nop/base-bench.log`, `nop/cand-bench.log`, `nop/reward.txt`,
  `nop/test-stdout.txt`.

## Source of the regression tests and benchmark

The hidden tests and `BenchmarkOnGet` are from the upstream MediaMTX test
files changed by PRs #6603 and #6666. The reference patch is the upstream
playback diff applied to the pinned base commit. See
`../SOURCES_AND_LICENSES.md`.

## Not included yet

No model trial, mutation-test suite, executable rubric/blocking document or
full anti-cheat audit is included in this bid-stage probe; those are part of
the final delivery and are not claimed here.
