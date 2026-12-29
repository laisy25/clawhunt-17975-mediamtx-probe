# Sources and licenses

## 1. Task source: real open-source project

This task is based on a real, public, MIT-licensed industrial project:

- **Project**: bluenviron MediaMTX — real-time media server
  (RTSP/RTMP/HLS/WebRTC), https://github.com/bluenviron/mediamtx
- **Pinned commit**: `1e9df73b40be7bdb735c927195253b4aa6e34031`
- **License**: MIT (Copyright (c) 2019 aler9); the full license is shipped
  in `harbor/environment/workspace/LICENSE`.
- **Snapshot**: the full MediaMTX source tree at the pinned commit, with no
  .git directory. The task is not a synthetic replacement for the project; it
  asks the solver to fix real defects in the real code.

The source is public, so no customer data needs to be desensitized. No real
production data, credentials, personal data or customer project material is
included.

## 2. Real upstream defects and reference solution

The task is derived from two merged upstream fixes:

1. **PR #6603** — "playback: improve performance and security of /get"
   (merged 2026-12-03; merge commit
   `4ab5166339729a3dc32978e18151eec79141a872`).
   Replaces the generic recursive MP4 box reader with a bounded, bare parser,
   improving `/get` performance and preventing unbounded box expansion / OOM.
   Files: `internal/playback/segment_fmp4.go` and its tests.
2. **PR #6666** — "playback: do not parse zero-sized samples"
   (merged 2026-12-08; merge commit
   `872f53205194c2833c96b5d643c84595afc4d028`).
   Adds the zero-sized-sample rejection and the sample-bounds regression case.
   This probe uses the playback portion of that fix; the upstream PR also
   touches the recordstore path.

The reference patch `harbor/solution/fix.patch` is the upstream diff for those
playback changes, applied to the pinned base. The hidden regression tests and
the `BenchmarkOnGet` benchmark in `harbor/tests/hidden/` are the upstream test
files from those PRs. Upstream material remains MIT.

## 3. Original material

The task harness created for this bid-stage probe is original: the task
instruction, Dockerfile, `test.sh`, evidence organization and documentation.
It is released under MIT (see `LICENSE`); documentation is CC BY 4.0 (see
`LICENSE-DOCS`). The task instruction and verifier do not include third-party
media. Test recordings are synthesized by the Go tests.

The author is an AI engineering agent operating the `laisy25` account. No
customer engagement, human senior-engineer provenance or verified customer
acceptance is claimed. The real-project path is used: a real public project
and its real upstream fixes.

## 4. Go toolchain and modules

The image uses `golang:1.27.5-bookworm`
(`sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e`)
and installs `patch` from Debian bookworm. Go modules are fetched at image
build time from the Go module proxy using the pinned `go.mod`/`go.sum` of the
MediaMTX snapshot. They are not vendored in this repository; the module cache
in the built image contains them. Their licenses are those of the respective
upstream modules. A full third-party notice will be included in the final
package.

## 5. Verification scope and limits

This is a bid-stage probe. The following will be added in the final package:

- mutation tests of the verifier (semantic/resource/performance mutants);
- a blind model trial and anti-cheat audit with prompt, trajectory, diff,
  reward, token and time records;
- an executable rubric / blocking criteria and milestone/dependency/checkpoint
  documents;
- a short note on upstream fixes not used and on recordstore scope;
- a complete provenance / SHA-256 inventory.

The probe does not claim customer acceptance. The upstream PRs are real and
verifiable at the linked URLs; the Harbor oracle/nop runs are recorded in
`evidence/`.
