#!/usr/bin/env bash
# phext-portal deploy — STAGED, not run. The portal's home (domain/path) is
# Will's decision; this script is parameterised by that decision.
#
# Required environment:
#   PORTAL_DIR   remote directory on the target host that will hold the site
#                (e.g. /sites/web/<host>/ once the home is named)
#   PORTAL_URL   public base URL the site will answer at
#                (e.g. https://<host>/ or https://<host>/<path>/)
# Optional:
#   PORTAL_REMOTE  ssh target (default: wbic16@100.78.221.38 — awsbox, tailnet)
#
# What it does:
#   1. rsyncs index.html + fonts/ to $PORTAL_REMOTE:$PORTAL_DIR (no --delete:
#      the target may share a directory until the home is settled).
#   2. Verifies served bytes: fetches $PORTAL_URL/index.html and
#      $PORTAL_URL/fonts/Emise-v5.woff2 and compares SHA-256 against the
#      local tree. Any mismatch is a hard failure.
#
# Notes:
#   - awsbox gives wbic16 no passwordless sudo. If $PORTAL_DIR needs root,
#     Will runs the mkdir/chown leg; this script fails loudly on permission
#     errors rather than working around them.
#   - The page carries its build EE stamp. At go-live, bump the stamp in
#     index.html and commit before running this script, so the deployed
#     surface shows the epoch it deployed at.
set -euo pipefail

: "${PORTAL_DIR:?set PORTAL_DIR to the remote site directory}"
: "${PORTAL_URL:?set PORTAL_URL to the public base URL (with trailing slash)}"
PORTAL_REMOTE="${PORTAL_REMOTE:-wbic16@100.78.221.38}"
cd "$(dirname "$0")"

EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "Deploying phext-portal at EE $EE -> $PORTAL_REMOTE:$PORTAL_DIR ($PORTAL_URL)"

rsync -az index.html fonts/ "$PORTAL_REMOTE:$PORTAL_DIR/"

fail=0
for f in index.html fonts/Emise-v5.woff2; do
  local_sha=$(sha256sum "$f" | awk '{print $1}')
  served_sha=$(curl -fsS --max-time 30 "${PORTAL_URL}${f}" | sha256sum | awk '{print $1}')
  if [ "$local_sha" = "$served_sha" ]; then
    echo "OK   $f  $local_sha"
  else
    echo "FAIL $f  local=$local_sha served=$served_sha"
    fail=1
  fi
done
[ "$fail" -eq 0 ] && echo "Served bytes verified for all files." || { echo "Verification FAILED."; exit 1; }
