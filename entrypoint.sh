#!/bin/sh
set -euo pipefail

# Start services in background
/usr/sbin/dnsmasq --no-daemon --no-resolv &
# /usr/sbin/dnsmasq --conf-file="$conf" --no-daemon --no-resolv &
PID_DNSMASQ=$!

# Example: replace with your actual webdir startup command
/usr/local/bin/webdir -4 0.0.0.0 -l debug /opt/ztp &
PID_WEBDIR=$!

# Optional: handle termination signals to gracefully stop children
cleanup() {
  echo "Shutting down..."
  kill -TERM "$PID_DNSMASQ" 2>/dev/null || true
  kill -TERM "$PID_WEBDIR" 2>/dev/null || true
  wait "$PID_DNSMASQ" "$PID_WEBDIR" 2>/dev/null || true
}
trap cleanup TERM INT

# Wait for any of the services to exit; you can also use wait -n to exit on first failure
wait -n

# Exit with the status of the first service that exits
exit $?
