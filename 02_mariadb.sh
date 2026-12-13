#!/usr/bin/env bash
# Step 2: Start MariaDB and Redis and set the MariaDB root password.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.env
source "${SCRIPT_DIR}/config.env"

echo "=== STEP 2: MARIADB AND REDIS ==="

sudo systemctl enable --now mariadb
sudo systemctl enable --now redis-server

# Use utf8mb4 so Frappe can store all characters.
sudo tee /etc/mysql/mariadb.conf.d/99-frappe.cnf >/dev/null <<'EOF'
[mysqld]
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
character-set-client-handshake = FALSE
EOF

sudo systemctl restart mariadb

# Set the root password. Keep unix_socket login so "sudo mariadb" still works.
sudo mariadb <<SQL
ALTER USER 'root'@'localhost'
  IDENTIFIED VIA mysql_native_password USING PASSWORD('${MARIADB_ROOT_PASS}')
  OR unix_socket;
CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '${MARIADB_ROOT_PASS}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL

# Check that password login works over TCP.
mariadb -h 127.0.0.1 -u root -p"${MARIADB_ROOT_PASS}" -e "SELECT VERSION();"

redis-cli ping
echo "MariaDB and Redis are running."
