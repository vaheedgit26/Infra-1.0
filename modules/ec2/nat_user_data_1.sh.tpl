#!/usr/bin/env bash
set -euxo pipefail

echo "==== NAT INSTANCE SETUP START ===="

dnf install -y iptables-services

cat <<EOF > /etc/sysctl.d/99-nat.conf
net.ipv4.ip_forward = 1
net.ipv4.conf.all.rp_filter = 0
net.ipv4.conf.default.rp_filter = 0
EOF

sysctl --system

IFACE=$(ip -o -4 route show to default | awk '{print $5}')
SOURCE_CIDR="${source_cidr}"

# Disable reverse-path filtering on the actual network interface.
sysctl -w "net.ipv4.conf.${IFACE}.rp_filter=0"

echo "Using interface: $IFACE"
echo "Using source CIDR: $SOURCE_CIDR"

# This is a dedicated NAT instance, so clear existing rules.
iptables -F
iptables -t nat -F
iptables -t mangle -F
iptables -X

# Masquerade EKS-originated traffic when it leaves towards the internet.
iptables -t nat -A POSTROUTING \
  -s "$SOURCE_CIDR" \
  -o "$IFACE" \
  -j MASQUERADE

# Allow forwarded outbound traffic from EKS.
iptables -A FORWARD \
  -s "$SOURCE_CIDR" \
  -o "$IFACE" \
  -j ACCEPT

# Allow established return traffic back towards EKS.
iptables -A FORWARD \
  -d "$SOURCE_CIDR" \
  -i "$IFACE" \
  -m conntrack \
  --ctstate RELATED,ESTABLISHED \
  -j ACCEPT

# Persist rules across instance restarts.
systemctl enable iptables.service
iptables-save > /etc/sysconfig/iptables
systemctl restart iptables.service

echo "==== NAT INSTANCE SETUP COMPLETE ===="
