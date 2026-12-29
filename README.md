# ClawHunt #17975 — MediaMTX playback probe

> **Status: bid-stage probe, not the final task package.** This repository
> contains a working slice of the Harbor 1.4 expert task proposed for
> ClawHunt #17975 (audio/video processing · performance and capacity
> engineering · expert). The task source is a **real public industrial
> project**, not a synthetic service: [MediaMTX](https://github.com/bluenviron/mediamtx)
> (MIT) at commit `1e9df73b40be7bdb735c927195253b4aa6e34031`. The reference
> solution is derived from the upstream merged fixes
> [#6603](https://github.com/bluenviron/mediamtx/pull/6603) and
> [#6666](https://github.com/bluenviron/mediamtx/pull/6666).

## What it is

MediaMTX is a real-time media server. Its playback server exposes `/get` to
download recorded fMP4 segments as `format=fmp4` or `format=mp4`. The task is
to harden and speed up the fMP4 playback parser in `internal/playback`:

- stop using an unbounded recursive MP4 box reader that can expand crafted
  box structures and exhaust memory;
- reject zero-sized `trun` samples (upstream issue #6666) and samples that
  extend past the enclosing `mdat`, including when the requested duration
  ends inside the sample;
- preserve valid `/get` responses (full and partial recordings) and the
  existing error contract;
- make `/get` faster and allocate less memory. A hidden benchmark compares
  the candidate with a pristine copy of the base source on the same machine.

## Verified results

Environment: Harbor **0.31.0**, rootless Docker **29.1.3**, Go **1.27.5**
(`golang:1.27.5-bookworm@sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e`),
2 CPUs, 2048 MB, runtime network `none`. MediaMTX base commit
`1e9df73b40be7bdb735c927195253b4aa6e34031`.

| Run | Reward | Hidden tests | fmp4/full | mp4/full | B/op fmp4/full | Network |
| --- | --- | --- | --- | --- | --- | --- |
| `oracle` | **1.0** | pass | 184.44 ms → 57.37 ms (**0.311×**) | 178.21 ms → 55.61 ms (**0.312×**) | 26.91 MB → 17.53 MB (0.651×) | `lo` |
| `nop` | **0.0** | fail | 179.33 ms → 197.91 ms (1.104×) | 188.09 ms → 188.53 ms (1.002×) | 26.91 MB → 26.92 MB (1.000×) | `lo` |

Gates: candidate `ns/op <= 0.60 × baseline` and `B/op <= 0.80 × baseline`
on both full-response cases, plus the upstream regression tests. The base
source fails the new tests (`TestOnGetRecordingPartLayout`,
`TestSegmentFMP4MuxPartsSampleBoundsAtCutoff`,
`TestSegmentFMP4MuxPartsZeroSampleSize`); the reference passes them. The
reference reduces the two full-response `ns/op` values to ~0.31× and
allocations to 0.65×/0.57×.

Raw evidence:
[oracle](evidence/oracle/summary.txt),
[nop](evidence/nop/summary.txt),
[oracle tests](evidence/oracle/tests.log),
[nop tests](evidence/nop/tests.log).

## Layout

```
harbor/
  task.toml, instruction.md
  environment/Dockerfile, docker-compose.yaml, workspace/   # MediaMTX snapshot
  solution/fix.patch, solve.sh                              # upstream playback fixes
  tests/test.sh, tests/hidden/                              # upstream tests + benchmark
  tests/baseline.tar.gz                                     # pristine base source
evidence/
  oracle/, nop/                                             # Harbor results and raw logs
```

## Reproduce

```bash
# Harbor 0.31.0 with a working Docker daemon
harbor run -p harbor -a oracle   # expect reward 1.0
harbor run -p harbor -a nop      # expect reward 0.0
```

Local package check (inside the built image):

```bash
cd /app && go test ./internal/playback/...
```

## Boundaries

This is a bid-stage probe, not the final delivery:

- no mutation-test suite, model trial, anti-cheat audit, executable rubric,
  milestone decomposition, dependency graph or full telemetry record yet;
- the probe verifies the playback path; the final package will expand the
  playback regression cases and add mutation, model and audit evidence;
- no customer acceptance is claimed.

The final package for order #17975 will keep the real-project source and add
the remaining acceptance artifacts, a blind model trial with prompt,
trajectory, diff, reward, token and time records, and adversarial checks.

## Source and license

- Task source: [MediaMTX](https://github.com/bluenviron/mediamtx) at
  `1e9df73b40be7bdb735c927195253b4aa6e34031`, MIT.
- Reference solution: derived from upstream merged PRs #6603 and #6666 (MIT).
- Hidden tests and benchmark: from those upstream PRs (MIT).
- Task harness (instruction, Dockerfile, verifier): original, MIT.
- Documents: CC BY 4.0. No real production data, credentials or personal
  data; test media are synthesized by the Go tests. See
  [`SOURCES_AND_LICENSES.md`](SOURCES_AND_LICENSES.md) and
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
