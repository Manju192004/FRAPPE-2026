#!/usr/bin/env bash
# Step 4: Create the site and install HRMS on it.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.env
source "${SCRIPT_DIR}/config.env"

export PATH="$HOME/.local/bin:$PATH"

echo "=== STEP 4: CREATE SITE AND INSTALL HRMS ==="

cd "${BENCH_DIR}"

if [ ! -d "${BENCH_DIR}/sites/${SITE_NAME}" ]; then
  bench new-site "${SITE_NAME}" \
    --mariadb-root-password "${MARIADB_ROOT_PASS}" \
    --admin-password "${ADMIN_PASS}" \
    --no-mariadb-socket
else
  echo "Site already exists: ${SITE_NAME}"
fi

bench --site "${SITE_NAME}" install-app hrms
bench use "${SITE_NAME}"
bench --site "${SITE_NAME}" set-config host_name "http://${SITE_NAME}:8000"

# Let the browser find the site on this machine.
if ! grep -qE "[[:space:]]${SITE_NAME}([[:space:]]|$)" /etc/hosts; then
  echo "127.0.0.1 ${SITE_NAME}" | sudo tee -a /etc/hosts >/dev/null
fi

echo "Site ready: http://${SITE_NAME}:8000"
echo "Login: Administrator / ${ADMIN_PASS}"
