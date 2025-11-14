#!/bin/sh
set -euo pipefail

# IP tables rules
# SNAT traffic out eth0 interface
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

# Allow traffic between interfaces
iptables -A FORWARD -i eth1 -o eth0 -j ACCEPT
iptables -A FORWARD -i eth0 -o eth1 -m state --state RELATED,ESTABLISHED -j ACCEPT

# Start services in background
/usr/sbin/dnsmasq --no-daemon --no-resolv &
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
