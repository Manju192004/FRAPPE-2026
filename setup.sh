#!/usr/bin/env bash
# Run steps 1 to 4 in order. Then use 05_start.sh to start the server.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "${SCRIPT_DIR}/01_system_deps.sh"
bash "${SCRIPT_DIR}/02_mariadb.sh"
bash "${SCRIPT_DIR}/03_bench.sh"
bash "${SCRIPT_DIR}/04_site.sh"

echo
echo "Setup finished. Start the server with:"
echo "  ${SCRIPT_DIR}/05_start.sh"
