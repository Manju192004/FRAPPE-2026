# Frappe HRMS local setup scripts

These scripts are made from the commands in `frappe.cast`. The recording
tried the same setup but failed on three points: PyPI timeouts, a bench
folder with no apps, and Redis not running. The scripts fix those points.

## What you need

- Ubuntu 22.04 or 24.04 (or WSL2 with Ubuntu)
- Internet access
- `sudo` rights
- About 4 GB RAM and 10 GB free disk space

## How to run

```bash
cd frappe-hrms-setup
chmod +x *.sh
./setup.sh        # steps 1 to 4
./05_start.sh     # start the server, keep this terminal open
```

Then open http://site1.local:8000 and log in as `Administrator`
with password `admin`.

## Steps

| Script | What it does |
| --- | --- |
| `01_system_deps.sh` | Installs git, Python, MariaDB, Redis, Supervisor, Node 18 and yarn |
| `02_mariadb.sh` | Starts MariaDB and Redis, sets the MariaDB root password |
| `03_bench.sh` | Installs the `bench` command and creates `~/frappe-bench` with Frappe and HRMS |
| `04_site.sh` | Creates the site `site1.local` and installs HRMS on it |
| `05_start.sh` | Starts the Frappe development server |
| `setup.sh` | Runs steps 1 to 4 in order |

## Settings

Change names and passwords in `config.env` before you run the scripts:

```bash
BENCH_DIR="${HOME}/frappe-bench"
SITE_NAME="site1.local"
ADMIN_PASS="admin"
MARIADB_ROOT_PASS="rootpass"
FRAPPE_BRANCH="version-15"
HRMS_BRANCH="version-15"
```

If you change `MARIADB_ROOT_PASS` after step 2, run step 2 again.

## Flow diagram

```
  Start on Ubuntu 22.04 or 24.04 (or WSL2)
        |
        v
  config.env ---------> names, passwords, branches
        |
        v
  [1] 01_system_deps.sh
        |  apt: git, python3, mariadb, redis, supervisor,
        |       build tools, wkhtmltopdf
        |  Node 18 + yarn + pipx
        v
  [2] 02_mariadb.sh
        |  start MariaDB and Redis
        |  set root password to "rootpass"
        |  allow login over 127.0.0.1
        v
  [3] 03_bench.sh
        |  pipx install frappe-bench   -> bench command
        |  bench init ~/frappe-bench  -> Frappe 15 + Python env + Node
        |  bench get-app hrms        -> HRMS app in apps/hrms
        v
  [4] 04_site.sh
        |  create database site1_local
        |  bench new-site site1.local -> site1.local
        |  bench install-app hrms    -> HR tables in the database
        |  set host_name + /etc/hosts entry
        v
  [5] 05_start.sh
        |  bench start
        |   +-- port 8000  web server
        |   +-- port 9000  socketio
        |   +-- port 13000 worker
        |   +-- port 11311 redis queue
        |   +-- port 13311 redis cache
        v
  http://site1.local:8000  ->  login: Administrator / admin
```

`setup.sh` runs steps 1 to 4. Step 5 stays in its own terminal.

## Check the setup

```bash
cd ~/frappe-bench
bench --site site1.local show-config
bench --site site1.local mariadb -e "SHOW TABLES LIKE 'tabJob%';"
bench version
```

## Common problems

- **`bench: command not found`**: run `pipx ensurepath` and open a new shell.
- **PyPI connection timeout**: check your internet or proxy, then run step 3 again.
- **Redis connection refused**: run `sudo systemctl status redis-server`,
  then run step 5 again. `bench start` starts the Frappe Redis queues itself.
- **Port 8000 is busy**: stop the other program, or run
  `bench set-config -g developer_mode 1` and use another port.
- **wkhtmltopdf missing**: PDF printing does not work, but the site still runs.

## What the cast contained

The main commands in `frappe.cast`, with corrections:

| Cast command | Status in the cast | What the scripts do |
| --- | --- | --- |
| `git clone ... hrms`, `git clone ... frappe` | OK | Not needed. `bench init` and `bench get-app` clone them. |
| `sudo apt-get install mariadb-server redis-server supervisor ...` | OK | Same, plus Node 18 and yarn. |
| `ALTER USER 'root'@'localhost' IDENTIFIED BY 'rootpass'` | OK | Same, and keeps `sudo mariadb` login. |
| `pip install --break-system-packages frappe-bench` | OK, but unsafe | Uses `pipx`, which keeps the system Python clean. |
| `bench init --frappe-path ...` | Failed on PyPI timeout | Uses `bench init --frappe-branch version-15`. |
| `bench get-app /path/frappe-src` | Failed on build | Uses the HRMS app from GitHub. |
| Redis on port 11311 | Not running | `bench start` starts it through the Procfile. |
| `bench start` | Failed | Starts only after the site exists. |

The cast never created a site with `bench new-site`, and never installed
HRMS with `bench install-app hrms`. Steps 4 and 5 add them.
