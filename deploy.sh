#!/usr/bin/env bash
# Deploy gmcarshow.com static files to the droplet over Tailscale (SSH host: carshow).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
REMOTE_HOST="${REMOTE_HOST:-carshow}"
REMOTE_WEBROOT="${REMOTE_WEBROOT:-/sites/www/carshow/www}"
ARCHIVE="/tmp/carshow-deploy.tar.gz"

FILES=(
  index.htm
  carshow-2026.png
  sponsorship.png
)

cd "$ROOT"
export COPYFILE_DISABLE=1

echo "Building $ARCHIVE ..."
tar -czvf "$ARCHIVE" \
  --exclude='._*' \
  --exclude='.DS_Store' \
  "${FILES[@]}"

echo "Uploading to $REMOTE_HOST:/tmp/ ..."
scp "$ARCHIVE" "$REMOTE_HOST:/tmp/"

echo "Installing into $REMOTE_WEBROOT ..."
ssh "$REMOTE_HOST" bash -s <<EOF
set -euo pipefail
cd "$REMOTE_WEBROOT"
cp -p index.htm index.htm.bak-deploy 2>/dev/null || true
cp -p sponsorship.png sponsorship.png.bak-deploy 2>/dev/null || true
tar -xzvf /tmp/carshow-deploy.tar.gz
ls -la index.htm sponsorship.png carshow-2026.png
EOF

echo "Done. Check https://gmcarshow.com/ (hard refresh if needed)."
