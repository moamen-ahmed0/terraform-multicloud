#!/bin/bash
# ==================================================================
# cloudflared + token sync from OCI Vault
# ==================================================================
set -euo pipefail

exec > >(tee -a /var/log/cloudflared-bootstrap.log) 2>&1
echo "[cloudflared-bootstrap] starting $(date -Iseconds)"

# Add cloudflared.repo to /etc/yum.repos.d/
curl -fsSL https://pkg.cloudflare.com/cloudflared.repo | tee /etc/yum.repos.d/cloudflared.repo

# install cloudflared + OCI CLI (to read the token from Vault)
dnf install -y cloudflared python39-oci-cli

# Pulls the token from Vault and (re)starts cloudflared when it changes.
# Placeholder value means the token hasn't been set yet.
cat > /usr/local/bin/cloudflared-token-sync <<'EOF'
#!/bin/bash
set -euo pipefail
TOKEN=$(oci secrets secret-bundle get --auth instance_principal \
  --secret-id ${token_secret_id} \
  --query 'data."secret-bundle-content".content' --raw-output | base64 -d)
[ "$TOKEN" = "SET_TOKEN_IN_VAULT_CONSOLE" ] && exit 0
[ "$TOKEN" = "$(cat /etc/cloudflared/token 2>/dev/null)" ] && exit 0
if [ -f /etc/systemd/system/cloudflared.service ]; then
  printf %s "$TOKEN" > /etc/cloudflared/token
  systemctl restart cloudflared
else
  cloudflared service install "$TOKEN"
fi
echo "cloudflared token updated"
EOF
chmod 700 /usr/local/bin/cloudflared-token-sync

cat > /etc/systemd/system/cloudflared-token-sync.service <<'EOF'
[Unit]
Description=Sync Cloudflare Tunnel token from OCI Vault

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cloudflared-token-sync
EOF

cat > /etc/systemd/system/cloudflared-token-sync.timer <<'EOF'
[Unit]
Description=Sync Cloudflare Tunnel token from OCI Vault every minute

[Timer]
OnBootSec=30s
OnUnitActiveSec=1min

[Install]
WantedBy=timers.target
EOF

systemctl daemon-reload
systemctl enable --now cloudflared-token-sync.timer

echo "[cloudflared-bootstrap] done $(date -Iseconds)"
