#!/bin/bash
set -e

ip route replace default via 172.20.0.254 dev eth0
ip route replace 192.168.1.0/24 via 172.20.0.1 dev eth0

service squid start

exec /usr/sbin/sshd -D
