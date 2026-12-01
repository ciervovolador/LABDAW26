FROM ubuntu:22.04

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y bind9 dnsutils openssh-server iproute2 && \
    mkdir /var/run/sshd && \
    echo 'root:toor' | chpasswd && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config

# Copiar configuraciones de BIND
COPY named.conf /etc/bind/named.conf
COPY named.conf.local /etc/bind/named.conf.local
COPY named.conf.options /etc/bind/named.conf.options
COPY zones /etc/bind/zones
COPY start.sh /usr/local/bin/start.sh

EXPOSE 22
EXPOSE 53/tcp
EXPOSE 53/udp

CMD ["/usr/local/bin/start.sh"]

