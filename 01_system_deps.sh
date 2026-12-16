#!/usr/bin/env bash
# Step 1: Install system packages needed by Frappe and MariaDB.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

echo "=== STEP 1: SYSTEM PACKAGES ==="

sudo apt-get update

# Python build tools, MariaDB, Redis, process manager and PDF libraries.
sudo apt-get install -y --no-install-recommends \
  git curl ca-certificates build-essential pkg-config \
  python3-dev python3-pip python3-venv pipx \
  libmariadb-dev libffi-dev libssl-dev \
  mariadb-server mariadb-client \
  redis-server supervisor \
  xvfb libfontconfig1 libxrender1 libxext6 \
  libpango-1.0-0 libpangoft2-1.0-0 libcairo2 libgdk-pixbuf-2.0-0

# wkhtmltopdf makes PDF printing work. Ubuntu 26.04 has no package for it,
# so do not stop the setup if it is missing.
if ! command -v wkhtmltopdf >/dev/null 2>&1; then
  sudo apt-get install -y wkhtmltopdf 2>/dev/null \
    || echo "WARN: wkhtmltopdf is not in the Ubuntu 26.04 repos (PDF printing will not work)"
fi

# Node.js 20 or newer is needed to build the front-end assets.
if ! command -v node >/dev/null 2>&1; then
  echo "Installing Node.js 22..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt-get install -y nodejs
elif [ "$(node -v | cut -dv -f2 | cut -d. -f1)" -lt 20 ]; then
  echo "WARN: Node.js $(node -v) is too old. Install Node.js 22."
  exit 1
fi

# Frappe builds assets with yarn.
if ! command -v yarn >/dev/null 2>&1; then
  sudo npm install -g yarn
fi

# Make pipx apps (bench) available in this shell and later shells.
pipx ensurepath

echo "Python: $(python3 --version)"
echo "Node:   $(node -v)"
echo "npm:    $(npm -v)"
echo "Done. Open a new shell or run: export PATH=\"\$HOME/.local/bin:\$PATH\""
