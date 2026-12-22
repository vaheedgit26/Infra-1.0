#!/usr/bin/env bash
set -euxo pipefail

echo "==== NAT INSTANCE SETUP START ===="

dnf install -y iptables-services

systemctl enable iptables.service
systemctl restart iptables.service

cat <<EOF > /etc/sysctl.d/99-nat.conf
net.ipv4.ip_forward = 1
net.ipv4.conf.all.rp_filter = 0
net.ipv4.conf.default.rp_filter = 0
EOF

sysctl --system

IFACE=$(ip -o -4 route show to default | awk '{print $5}')

SOURCE_CIDR="${source_cidr}"

echo "Using interface: $IFACE"
echo "Using SOURCE CIDR: $SOURCE_CIDR"

iptables -F
iptables -t nat -F
iptables -t mangle -F
iptables -X

echo "Applying NAT rule for $SOURCE_CIDR via $IFACE"

iptables -t nat -A POSTROUTING -s $SOURCE_CIDR -o $IFACE -j MASQUERADE

iptables -A FORWARD -s $SOURCE_CIDR -o $IFACE -j ACCEPT
iptables -A FORWARD -d $SOURCE_CIDR -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT

service iptables save || iptables-save > /etc/sysconfig/iptables

echo "==== NAT INSTANCE SETUP COMPLETE ===="
