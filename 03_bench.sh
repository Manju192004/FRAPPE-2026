#!/usr/bin/env bash
# Step 3: Install the bench command and create a bench folder with
# Frappe and the HRMS app.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.env
source "${SCRIPT_DIR}/config.env"

export PATH="$HOME/.local/bin:$PATH"

echo "=== STEP 3: BENCH, FRAPPE AND HRMS ==="

if ! command -v bench >/dev/null 2>&1; then
  echo "Installing frappe-bench with pipx..."
  pipx install frappe-bench
fi

echo "bench version: $(bench --version)"

if [ ! -d "${BENCH_DIR}" ]; then
  echo "Creating bench folder: ${BENCH_DIR}"
  bench init --frappe-branch "${FRAPPE_BRANCH}" "${BENCH_DIR}"
else
  echo "Bench folder already exists: ${BENCH_DIR}"
fi

cd "${BENCH_DIR}"

if [ ! -d "${BENCH_DIR}/apps/hrms" ]; then
  echo "Getting the HRMS app..."
  bench get-app --branch "${HRMS_BRANCH}" https://github.com/frappe/hrms.git
else
  echo "HRMS app already exists."
fi

echo "Apps in this bench:"
ls -1 "${BENCH_DIR}/apps"
