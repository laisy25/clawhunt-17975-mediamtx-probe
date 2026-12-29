#!/bin/bash
set -euo pipefail
cd /app
patch -p1 --forward < /solution/fix.patch
go build ./internal/playback/...
