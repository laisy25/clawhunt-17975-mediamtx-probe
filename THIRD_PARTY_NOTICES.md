# Third-party notices

## MediaMTX

This task ships a snapshot of MediaMTX:

- Repository: https://github.com/bluenviron/mediamtx
- Commit: `1e9df73b40be7bdb735c927195253b4aa6e34031`
- License: MIT

```
MIT License

Copyright (c) 2019 aler9

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

The file is also present at
`harbor/environment/workspace/LICENSE` in this repository.

## Upstream changes

The reference patch includes changes from MediaMTX PRs #6603 and #6666,
merged upstream under the MIT license above. The hidden tests and benchmark
originate from the same upstream test files.

## Go modules

The Go modules required by MediaMTX are pinned in `go.mod` and `go.sum` and
are fetched at image build time; they are not vendored in this repository.
Their licenses remain those of the respective upstream modules. The final
delivery will include a generated notice for the module set.

## Toolchain

- `golang:1.27.5-bookworm` image, Go 1.27.5, BSD-style Go license.
- Debian bookworm `patch` package (GPL-2.0-or-later) installed as a build/runtime
  utility; it is not redistributed in this repository.
