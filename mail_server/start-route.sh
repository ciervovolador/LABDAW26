#!/bin/sh
set -eu

/usr/sbin/ip route replace default via 172.20.0.254 dev eth0

exec /usr/bin/dumb-init -- "$@"
