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

# Source VPC CIDRs allowed to use NAT
SOURCE_CIDRS="${jsonencode(source_cidrs)}"    # ("10.101.0.0/16")

# SOURCE_CIDRS=(
#   "10.101.0.0/16"
#   "10.102.0.0/16"
# )

sysctl -w "net.ipv4.conf.${IFACE}.rp_filter=0"

echo "Using interface: $IFACE"

iptables -F
iptables -t nat -F
iptables -t mangle -F
iptables -X

# Enable NAT and forwarding for each source VPC
for CIDR in "${SOURCE_CIDRS[@]}"; do

  echo "Configuring NAT for $CIDR"

  # Source NAT
  iptables -t nat -A POSTROUTING \
    -s "$CIDR" \
    -o "$IFACE" \
    -j MASQUERADE

  # Allow outbound forwarded traffic
  iptables -A FORWARD \
    -s "$CIDR" \
    -o "$IFACE" \
    -j ACCEPT

  # Allow established return traffic
  iptables -A FORWARD \
    -d "$CIDR" \
    -i "$IFACE" \
    -m conntrack \
    --ctstate RELATED,ESTABLISHED \
    -j ACCEPT

done

# Persist rules
systemctl enable iptables.service
service iptables save || iptables-save > /etc/sysconfig/iptables
# iptables-save > /etc/sysconfig/iptables
systemctl restart iptables.service

echo "==== NAT INSTANCE SETUP COMPLETE ===="
