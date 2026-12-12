#!/bin/sh
set -eu
# Keep stdout and stderr separate and drain both before exiting.
pace() {
  count=0
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$count" -eq 40 ]; then
      sleep 0.25
      count=0
    fi
    printf '%s\n' "$line"
    count=$((count+1))
  done
}
dir=$(mktemp -d /tmp/nexus-logs.XXXXXXXX)
mkfifo "$dir/out" "$dir/err"
pace <"$dir/out" &
out_pid=$!
pace <"$dir/err" >&2 &
err_pid=$!
/usr/local/bin/nexus-railway-entrypoint "$@" >"$dir/out" 2>"$dir/err" &
app_pid=$!
forward() {
  kill -"$1" "$app_pid" 2>/dev/null || :
}
trap 'forward TERM' TERM
trap 'forward INT' INT
while :; do
  code=0
  wait "$app_pid" || code=$?
  if [ "$code" -lt 128 ] || ! kill -0 "$app_pid" 2>/dev/null; then break; fi
done
trap '' TERM INT
wait "$out_pid" || exit 125
wait "$err_pid" || exit 125
unlink "$dir/out"
unlink "$dir/err"
rmdir "$dir"
exit "$code"
