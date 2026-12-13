#!/usr/bin/env bash
# Step 5: Start the Frappe development server.
# Stop it with Ctrl+C. Keep this terminal open while you use the site.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.env
source "${SCRIPT_DIR}/config.env"

export PATH="$HOME/.local/bin:$PATH"

echo "=== STEP 5: START FRAPPE ==="
echo "Site:   ${SITE_NAME}"
echo "Login:  Administrator / ${ADMIN_PASS}"
echo "Open:   http://${SITE_NAME}:8000"
echo

cd "${BENCH_DIR}"
bench start
