#!/bin/bash
set -euo pipefail

EXT_IP="203.0.113.20"
INT_IP="172.20.0.254"
EXT_GW="203.0.113.1"

DNS_IP="172.20.0.10"
APACHE_IP="172.20.0.11"
GRAFANA_IP="172.20.0.15"

EXT_IF=$(ip -o -4 addr show | awk -v ip="$EXT_IP" '$4 ~ ("^" ip "/") {print $2; exit}')
INT_IF=$(ip -o -4 addr show | awk -v ip="$INT_IP" '$4 ~ ("^" ip "/") {print $2; exit}')

echo "[+] Interfaz pública: ${EXT_IF:-NO DETECTADA}"
echo "[+] Interfaz privada: ${INT_IF:-NO DETECTADA}"

if [[ -z "$EXT_IF" || -z "$INT_IF" ]]; then
    echo "[!] No se detectaron las interfaces. Abortando."
    exit 1
fi

ip route replace default via "$EXT_GW" dev "$EXT_IF"

# Crear cadenas propias sin tocar las cadenas de Docker.
iptables -N CTF_FORWARD 2>/dev/null || true
iptables -t nat -N CTF_NAT_PREROUTING 2>/dev/null || true
iptables -t nat -N CTF_NAT_POSTROUTING 2>/dev/null || true

# Limpiar exclusivamente las cadenas del laboratorio.
iptables -F CTF_FORWARD
iptables -t nat -F CTF_NAT_PREROUTING
iptables -t nat -F CTF_NAT_POSTROUTING

# Enlazar las cadenas sin duplicar reglas.
iptables -C FORWARD -j CTF_FORWARD 2>/dev/null || iptables -I FORWARD 1 -j CTF_FORWARD
iptables -t nat -C PREROUTING -j CTF_NAT_PREROUTING 2>/dev/null || iptables -t nat -I PREROUTING 1 -j CTF_NAT_PREROUTING
iptables -t nat -C POSTROUTING -j CTF_NAT_POSTROUTING 2>/dev/null || iptables -t nat -I POSTROUTING 1 -j CTF_NAT_POSTROUTING

# DNS: TCP y UDP 53.
iptables -t nat -A CTF_NAT_PREROUTING -i "$EXT_IF" -d "$EXT_IP" -p udp --dport 53 -j DNAT --to-destination "$DNS_IP"
iptables -t nat -A CTF_NAT_PREROUTING -i "$EXT_IF" -d "$EXT_IP" -p tcp --dport 53 -j DNAT --to-destination "$DNS_IP"

# Grafana: TCP 3000.
iptables -t nat -A CTF_NAT_PREROUTING -i "$EXT_IF" -d "$EXT_IP" -p tcp --dport 3000 -j DNAT --to-destination "$GRAFANA_IP"

# Apache: únicamente HTTP y HTTPS.
iptables -t nat -A CTF_NAT_PREROUTING -i "$EXT_IF" -d "$EXT_IP" -p tcp -m multiport --dports 80,443 -j DNAT --to-destination "$APACHE_IP"

# Permisos de forwarding para los servicios publicados.
iptables -A CTF_FORWARD -i "$EXT_IF" -o "$INT_IF" -d "$DNS_IP" -p udp --dport 53 -j ACCEPT
iptables -A CTF_FORWARD -i "$EXT_IF" -o "$INT_IF" -d "$DNS_IP" -p tcp --dport 53 -j ACCEPT
iptables -A CTF_FORWARD -i "$EXT_IF" -o "$INT_IF" -d "$APACHE_IP" -p tcp -m multiport --dports 80,443 -j ACCEPT
iptables -A CTF_FORWARD -i "$EXT_IF" -o "$INT_IF" -d "$GRAFANA_IP" -p tcp --dport 3000 -j ACCEPT

# NAT de retorno para clientes de la red pública simulada.
iptables -t nat -A CTF_NAT_POSTROUTING -s 203.0.113.0/24 -o "$INT_IF" -d "$DNS_IP" -p udp --dport 53 -j MASQUERADE
iptables -t nat -A CTF_NAT_POSTROUTING -s 203.0.113.0/24 -o "$INT_IF" -d "$DNS_IP" -p tcp --dport 53 -j MASQUERADE
iptables -t nat -A CTF_NAT_POSTROUTING -s 203.0.113.0/24 -o "$INT_IF" -d "$APACHE_IP" -p tcp -m multiport --dports 80,443 -j MASQUERADE
iptables -t nat -A CTF_NAT_POSTROUTING -s 203.0.113.0/24 -o "$INT_IF" -d "$GRAFANA_IP" -p tcp --dport 3000 -j MASQUERADE

# Salida a Internet desde la red privada.
iptables -t nat -A CTF_NAT_POSTROUTING -s 172.20.0.0/24 -o "$EXT_IF" -j MASQUERADE

echo "[+] Reglas del laboratorio configuradas."
exec tail -f /dev/null
