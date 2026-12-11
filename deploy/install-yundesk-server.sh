#!/usr/bin/env bash
set -euo pipefail

# YunDesk Native Self-Hosted Server Installer (Debian / Ubuntu amd64, systemd + coturn, NO Docker)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <YOUR_PUBLIC_IP>

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root (sudo)." >&2
  exit 1
fi

EXTERNAL_IP="${1:-}"
if [[ -z "$EXTERNAL_IP" ]]; then
  EXTERNAL_IP="$(curl -fsSL https://ifconfig.me 2>/dev/null || curl -fsSL https://api.ipify.org 2>/dev/null || true)"
fi
if [[ -z "$EXTERNAL_IP" ]]; then
  echo "Usage: sudo bash install-yundesk-server.sh <YOUR_PUBLIC_IP>" >&2
  exit 1
fi

INTERNAL_IP="$(hostname -I | awk '{print $1}')"
SIGNAL_PORT="${SIGNAL_PORT:-9099}"
TURN_PORT="${TURN_PORT:-3478}"
TURN_SECRET="$(openssl rand -hex 32)"

echo "==> Installing dependencies (coturn, openssl, curl)..."
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq coturn openssl curl ca-certificates

echo "==> Downloading YunDesk server binary..."
mkdir -p /opt/yundesk /etc/yundesk /var/lib/yundesk
# Client and server releases are published independently.
curl -fsSL "https://github.com/AiyaFun/yundesk-public/releases/download/v2.0.12/yundesk-server-linux-amd64.tar.gz" \
  | tar -xz -C /opt/yundesk
chmod +x /opt/yundesk/yundesk_server /opt/yundesk/generate_certs.sh

echo "==> Generating TLS certificates..."
(cd /opt/yundesk && bash /opt/yundesk/generate_certs.sh "$EXTERNAL_IP" || true)

echo "==> Writing /etc/yundesk/server.env..."
cat >/etc/yundesk/server.env <<EOF
EXTERNAL_IP=${EXTERNAL_IP}
INTERNAL_IP=${INTERNAL_IP}
CROSSDESK_SERVER_PORT=${SIGNAL_PORT}
COTURN_PORT=${TURN_PORT}
COTURN_AUTH_SECRET=${TURN_SECRET}
COTURN_CREDENTIAL_TTL_SECONDS=3600
EOF
chmod 600 /etc/yundesk/server.env

echo "==> Configuring coturn..."
cat >/etc/turnserver.conf <<EOF
listening-port=${TURN_PORT}
listening-ip=${INTERNAL_IP}
relay-ip=${INTERNAL_IP}
external-ip=${EXTERNAL_IP}/${INTERNAL_IP}
min-port=50000
max-port=60000
use-auth-secret
static-auth-secret=${TURN_SECRET}
realm=yundesk
fingerprint
no-multicast-peers
no-cli
EOF

if [[ -f /etc/default/coturn ]]; then
  sed -i 's/^#\?TURNSERVER_ENABLED=.*/TURNSERVER_ENABLED=1/' /etc/default/coturn
fi

echo "==> Creating systemd service /etc/systemd/system/yundesk-server.service..."
cat >/etc/systemd/system/yundesk-server.service <<EOF
[Unit]
Description=YunDesk Signaling Server (Native)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=/opt/yundesk
EnvironmentFile=/etc/yundesk/server.env
ExecStart=/opt/yundesk/yundesk_server ${SIGNAL_PORT}
Restart=always
RestartSec=3
LimitNOFILE=32768

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now coturn yundesk-server

echo ""
echo "============================================================"
echo "  YunDesk Server deployed successfully!"
echo "  Server IP   : ${EXTERNAL_IP}"
echo "  Signal Port : ${SIGNAL_PORT}"
echo "  TURN Port   : ${TURN_PORT} (UDP/TCP), Relay: 50000-60000/UDP"
echo ""
echo "  Open these ports in your cloud firewall, then enter"
echo "  ${EXTERNAL_IP} : ${SIGNAL_PORT} in YunDesk -> Settings."
echo "============================================================"
