#!/usr/bin/env bash
set -euxo pipefail

echo "==== NAT INSTANCE SETUP START ===="

dnf install -y iptables-services

# Enable IPv4 forwarding and disable reverse path filtering
cat <<EOF > /etc/sysctl.d/99-nat.conf
net.ipv4.ip_forward = 1
net.ipv4.conf.all.rp_filter = 0
net.ipv4.conf.default.rp_filter = 0
EOF

sysctl --system

# Identify the outbound network interface
IFACE=$(ip -o -4 route show to default | awk '{print $5}')

# Source VPC CIDRs allowed to use NAT
# Terraform generates the CIDR list; Bash receives a native array.
SOURCE_CIDRS=( ${join(" ", source_cidrs)} )

sysctl -w "net.ipv4.conf.$${IFACE}.rp_filter=0"

echo "Using interface: $IFACE"
echo "Source CIDRs: $${SOURCE_CIDRS[*]}"

# Clear existing rules (dedicated NAT instance)
iptables -F
iptables -t nat -F
iptables -t mangle -F
iptables -X

# Configure NAT and forwarding for each source VPC
for CIDR in "$${SOURCE_CIDRS[@]}"; do

  echo "Configuring NAT for $CIDR"

  # Source NAT
  iptables -t nat -A POSTROUTING \
    -s "$CIDR" \
    -o "$IFACE" \
    -j MASQUERADE

  # Allow outbound forwarding
  iptables -A FORWARD \
    -s "$CIDR" \
    -o "$IFACE" \
    -j ACCEPT

  # Allow return traffic
  iptables -A FORWARD \
    -d "$CIDR" \
    -i "$IFACE" \
    -m conntrack \
    --ctstate RELATED,ESTABLISHED \
    -j ACCEPT

done

# Persist firewall rules
systemctl enable iptables.service

iptables-save > /etc/sysconfig/iptables

systemctl restart iptables.service

echo "==== NAT INSTANCE SETUP COMPLETE ===="
