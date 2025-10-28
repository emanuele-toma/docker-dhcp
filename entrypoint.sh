#!/bin/sh

cat > /etc/dnsmasq.conf <<EOF
port=0
interface=${INTERFACE:-eth0}
bind-interfaces
dhcp-range=${DHCP_RANGE:-192.168.10.100,192.168.10.200,12h}
dhcp-option=3,${GATEWAY:-192.168.10.1}
dhcp-option=6,${DNS_SERVERS:-8.8.8.8,8.8.4.4}
EOF

echo "Starting dnsmasq with the following configuration:"
cat /etc/dnsmasq.conf

dnsmasq -k --log-dhcp
