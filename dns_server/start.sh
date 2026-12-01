#!/bin/bash
set -e

ip route replace default via 172.20.0.254 dev eth0

named -g -c /etc/bind/named.conf &

exec /usr/sbin/sshd -D
