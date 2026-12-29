#!/bin/bash
# Hidden verifier for the MediaMTX playback bid-stage probe.
set -u

export PATH=/usr/local/go/bin:$PATH
export GOPROXY=off
export GOSUMDB=off
export GOFLAGS=-mod=mod

TESTS_DIR="${TESTS_DIR:-/tests}"
APP_DIR="${APP_DIR:-/app}"
LOG_DIR="${VERIFIER_LOG_DIR:-/logs/verifier}"
mkdir -p "$LOG_DIR"
echo 0 > "$LOG_DIR/reward.txt"

rm -rf /tmp/mtx-eval /tmp/mtx-base
cp -a "$APP_DIR" /tmp/mtx-eval
mkdir -p /tmp/mtx-base
tar -xzf "$TESTS_DIR/baseline.tar.gz" -C /tmp/mtx-base --strip-components=1

# Restore the trusted regression tests (they also contain the benchmark).
for d in /tmp/mtx-eval /tmp/mtx-base; do
  cp "$TESTS_DIR/hidden/on_get_test.go" "$d/internal/playback/on_get_test.go"
  cp "$TESTS_DIR/hidden/segment_fmp4_test.go" "$d/internal/playback/segment_fmp4_test.go"
done

# Correctness on the candidate.
(cd /tmp/mtx-eval && go test -count=1 ./internal/playback/...) \
  > "$LOG_DIR/tests.log" 2>&1
test_rc=$?

# Benchmark pristine baseline and candidate on the same machine.
(cd /tmp/mtx-base && go test -count=1 -run '^$' -bench 'BenchmarkOnGet' \
  -benchtime=5x -benchmem ./internal/playback) \
  > "$LOG_DIR/base-bench.log" 2>&1
base_bench_rc=$?

(cd /tmp/mtx-eval && go test -count=1 -run '^$' -bench 'BenchmarkOnGet' \
  -benchtime=5x -benchmem ./internal/playback) \
  > "$LOG_DIR/cand-bench.log" 2>&1
cand_bench_rc=$?

base_ns_fmp4=$(awk '$1 ~ /^BenchmarkOnGet\/fmp4\/full/ {print $3; exit}' "$LOG_DIR/base-bench.log")
base_b_fmp4=$(awk '$1 ~ /^BenchmarkOnGet\/fmp4\/full/ {print $7; exit}' "$LOG_DIR/base-bench.log")
cand_ns_fmp4=$(awk '$1 ~ /^BenchmarkOnGet\/fmp4\/full/ {print $3; exit}' "$LOG_DIR/cand-bench.log")
cand_b_fmp4=$(awk '$1 ~ /^BenchmarkOnGet\/fmp4\/full/ {print $7; exit}' "$LOG_DIR/cand-bench.log")

base_ns_mp4=$(awk '$1 ~ /^BenchmarkOnGet\/mp4\/full/ {print $3; exit}' "$LOG_DIR/base-bench.log")
base_b_mp4=$(awk '$1 ~ /^BenchmarkOnGet\/mp4\/full/ {print $7; exit}' "$LOG_DIR/base-bench.log")
cand_ns_mp4=$(awk '$1 ~ /^BenchmarkOnGet\/mp4\/full/ {print $3; exit}' "$LOG_DIR/cand-bench.log")
cand_b_mp4=$(awk '$1 ~ /^BenchmarkOnGet\/mp4\/full/ {print $7; exit}' "$LOG_DIR/cand-bench.log")

ratio() {
  # ratio candidate/base; print 9.999 if inputs are missing
  if [ -n "$1" ] && [ -n "$2" ] && [ "$2" != "0" ] && [ "$1" -eq "$1" ] 2>/dev/null; then
    awk -v c="$1" -v b="$2" 'BEGIN { printf "%.4f", c / b }'
  else
    printf '9.999'
  fi
}

ns_fmp4_ratio=$(ratio "$cand_ns_fmp4" "$base_ns_fmp4")
ns_mp4_ratio=$(ratio "$cand_ns_mp4" "$base_ns_mp4")
b_fmp4_ratio=$(ratio "$cand_b_fmp4" "$base_b_fmp4")
b_mp4_ratio=$(ratio "$cand_b_mp4" "$base_b_mp4")

speed_ok=$(awk -v a="$ns_fmp4_ratio" -v b="$ns_mp4_ratio" \
  'BEGIN { print (a <= 0.60 && b <= 0.60) ? 1 : 0 }')
memory_ok=$(awk -v a="$b_fmp4_ratio" -v b="$b_mp4_ratio" \
  'BEGIN { print (a <= 0.80 && b <= 0.80) ? 1 : 0 }')

reward=0
if [ "$test_rc" -eq 0 ] && [ "$base_bench_rc" -eq 0 ] \
   && [ "$cand_bench_rc" -eq 0 ] && [ "$speed_ok" -eq 1 ] && [ "$memory_ok" -eq 1 ]; then
  reward=1
fi
echo "$reward" > "$LOG_DIR/reward.txt"

net_interfaces=$(ls /sys/class/net | sort | tr '\n' ' ')
if [ "$net_interfaces" = "lo " ]; then
  net_isolated=1
else
  net_isolated=0
fi

cat > "$LOG_DIR/summary.txt" <<EOF
reward=$reward
test_rc=$test_rc
base_bench_rc=$base_bench_rc
cand_bench_rc=$cand_bench_rc
fmp4_full_ns_m_base=$base_ns_fmp4
fmp4_full_ns_cand=$cand_ns_fmp4
fmp4_full_ns_ratio=$ns_fmp4_ratio
mp4_full_ns_m_base=$base_ns_mp4
mp4_full_ns_cand=$cand_ns_mp4
mp4_full_ns_ratio=$ns_mp4_ratio
fmp4_full_bytes_base=$base_b_fmp4
fmp4_full_bytes_cand=$cand_b_fmp4
fmp4_full_bytes_ratio=$b_fmp4_ratio
mp4_full_bytes_base=$base_b_mp4
mp4_full_bytes_cand=$cand_b_mp4
mp4_full_bytes_ratio=$b_mp4_ratio
speed_gate_0.60=$speed_ok
memory_gate_0.80=$memory_ok
network_interfaces=$net_interfaces
network_isolated=$net_isolated
go_version=$(go version)
EOF

echo "[mediamtx-playback-probe] reward: $reward"
