# MediaMTX playback: fMP4 parser performance and memory hardening

`/app` is a snapshot of the MIT-licensed MediaMTX project at commit
`1e9df73b40be7bdb735c927195253b4aa6e34031`. MediaMTX is a real-time media
server; the playback server exposes `/get` to download recorded fMP4 segments
as `format=fmp4` or `format=mp4`. The playback implementation is in
`internal/playback`.

Two real field reports describe the current fMP4 path:

1. **Unbounded box parsing / memory growth.** The segment parser uses a
   generic recursive MP4 box reader. Externally crafted recordings can make
   box structures expand without meaningful bounds, causing very high memory
   use (out-of-memory) and slow `/get` responses. Parsing must be bounded by
   the enclosing box and file sizes and must reject malformed structures
   before allocating based on untrusted counts or sizes.
2. **Zero-sized samples and sample bounds.** A `trun` sample entry with
   `sampleSize == 0` is currently accepted and causes unnecessary allocations;
   it must be rejected. A sample that extends past the enclosing `mdat` must be
   rejected even when the requested playback duration cuts off inside that
   sample.

## Task

Rework the fMP4 segment parsing in `internal/playback` so that:

- malformed, truncated or out-of-bounds boxes are rejected at the first
  invalid box, size, count or offset, rather than being parsed recursively;
- a `trun` entry with sample size 0 is rejected as `invalid sample size`;
- a sample that extends past `mdat` is rejected as
  `trun samples extend past mdat`, including when the requested duration ends
  inside the sample;
- valid recordings keep producing the same `/get` responses for both
  `format=fmp4` and `format=mp4`; partial trailing parts that are incomplete
  remain usable when they contain a complete prefix, as today;
- all existing tests and public behaviour continue to pass;
- the hot path is faster and allocates less memory. A hidden benchmark runs
  `BenchmarkOnGet` on a pristine copy of the base source and on your code on
  the same machine. On both `fmp4/full` and `mp4/full`, your code must be at
  least **1.7x faster** (`ns/op <= 0.60 * baseline`) and must use at most
  **0.80x** the baseline `B/op`.

## Error contract

Preserve the existing error strings; hidden tests assert them. The reference
behaviour uses these messages (with the formats shown):

- `moof box not found`
- `invalid moof box size: %d`
- `mdat box not found`
- `invalid mdat box size: %d`
- `invalid mfhd box`
- `traf box not found`
- `invalid traf box size: %d`
- `invalid tfhd box`
- `invalid tfdt box`
- `trun box not found`
- `invalid trun box size`
- `unsupported trun version or flags`
- `invalid trun sample count: %d`
- `trun data offset is outside mdat`
- `invalid track ID: %v`
- `invalid sample size`
- `trun samples extend past mdat`

## Environment and constraints

- Go 1.27 is installed; the module cache is populated and the runtime is
  offline. Do not add new modules or network calls.
- Work only in `/app`; do not modify the hidden verifier. The verifier
  restores the playback test files from a trusted copy before running.
- Run the package tests with:
  ```bash
  cd /app && go test ./internal/playback/...
  ```
- The benchmark used by the verifier is the benchmark added with the upstream
  regression tests; use the same approach to check your own performance.
