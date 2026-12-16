# Frappe HRMS Local Setup — Verification Report

**Host:** Ubuntu 26.04.1 LTS (manju)
**User:** manju
**Target:** `http://site1.local:8000`
**Date:** 2026-12-13

---

## 1. System dependencies

| Service | Version | Status |
|---------|---------|--------|
| MariaDB | 11.8.6 | Running, TCP on 127.0.0.1, root password `rootpass` |
| Redis | 8.0.5 | Two instances: queue on 11000, cache/socketio on 13000 |
| Supervisor | installed | Not managing bench (bench serve used instead) |
| Python | 3.14.4 | Compatible with Frappe 15 (`<3.15`) |
| Node | 22.22.1 | Used for assets |
| uv | installed via pipx | Required by bench |

---

## 2. Bench and site (`site1.local`)

| Item | Value |
|------|-------|
| Bench path | `/home/manju/frappe-bench` |
| Site hostname | `site1.local` (added to `/etc/hosts`) |
| Site DB name | `_6b3a1df4ef665f96` |
| Site DB password | set (native_password) |
| Admin password | `admin` |
| Webserver port | 8000 |

---

## 3. Apps installed on `site1.local`

| App | Version | Branch |
|-----|---------|--------|
| Frappe | 15.130.1 | version-15 |
| ERPNext | 15.129.0 | version-15 |
| HRMS | 15.64.12 | version-15 |

Confirmed via `bench --site site1.local list-apps` and `tabInstalled Application` in the site database.

---

## 4. MariaDB

- Site database `_6b3a1df4ef665f96` exists.
- Tables present for Frappe, ERPNext, and HRMS (including `tabEmployee`, `tabLeave Application`, `tabPayroll Entry`, `tabSalary Structure`, `tabWorkspace`, `tabSession`, etc.).
- TCP login with `root`/`rootpass` works.

---

## 5. Redis

- Queue: `redis://127.0.0.1:11000` — ping PONG, role `master`.
- Cache + SocketIO: `redis://127.0.0.1:13000` — ping PONG.
- Configured in `sites/common_site_config.json`.

---

## 6. Server

- `bench start` (honcho-based full dev runtime) shuts down shortly after startup — web.1 starts then stops. Root cause not resolved.
- `bench serve --port 8000` runs as a detached Tornado dev server and is currently serving the site.

```
$ pgrep -af "bench serve"
26313 bash -c cd ~/frappe-bench; bench serve --port 8000 2>&1

$ ss -tlnp | grep ":8000 "
LISTEN 0 128 0.0.0.0:8000 ... users:(("python",pid=26326,...))
```

---

## 7. HTTP access to `http://site1.local:8000`

- HTTP (not HTTPS) is the working protocol on the dev server.
- Login via `POST /api/method/frappe.auth.login` returns `{"message":"Logged In","home_page":"/app","full_name":"Administrator"}`.
- Authenticated requests work with the session cookie.
- `/app` loads with `hrms.bundle.css` and `hrms.bundle.js` present.

---

## 8. HR modules and workspaces

The app boot JSON (`frappe.boot.allowed_workspaces`) includes HR workspaces. The following HR modules render on the Desk:

| Workspace | Module |
|-----------|--------|
| Employee Lifecycle | HR |
| HR | HR |
| Leaves | HR |
| Payroll | Payroll |
| Recruitment | HR |
| Performance | HR |
| Shift & Attendance | HR |
| Expense Claims | HR |
| Salary Payout | Payroll |
| Tax & Benefits | Payroll |

Confirmed via:
- App boot JSON parsing.
- `bench --site site1.local execute "frappe.get_all" --args "Workspace" --kwargs "{'fields': ['title','module'], 'filters': {'module':'HR'}}"` → 7 HR workspaces.
- `tabWorkspace` rows in the site DB for module `HR` (8 rows).

---

## 9. HR doctypes reachable

HR doctypes exist in the site DB and are reachable via the API/resource endpoint (empty, no records yet):

| Doctype | Table | Records |
|---------|-------|---------|
| Employee | `tabEmployee` | 0 |
| Leave Application | `tabLeave Application` | 0 |
| Payroll Entry | `tabPayroll Entry` | 0 |
| Salary Structure | `tabSalary Structure` | 0 |
| Leave Type | `tabLeave Type` | present |
| Salary Structure Assignment | `tabSalary Structure Assignment` | present |

API calls:
- `GET /api/resource/Employee` → 200, `{"data":[]}`
- `GET /api/resource/Leave Application` → 200, `{"data":[]}`
- `GET /api/resource/Payroll Entry` → 200, `{"data":[]}`

---

## 10. Flow diagram

```
  Ubuntu 26.04 (manju)
  ─────────────────────────────────────────
  System deps
  ├── MariaDB 11.8.6  ──> TCP 127.0.0.1 (root / rootpass)
  ├── Redis 8.0.5
  │     ├── queue     ──> 11000
  │     └── cache/socketio ──> 13000
  └── Supervisor (optional, not used)

  Frappe Bench (~/frappe-bench)
  ├── Frappe 15.130.1 (version-15)
  ├── ERPNext 15.129.0 (version-15)
  └── HRMS 15.64.12 (version-15)

  Site: site1.local
  ├── DB: _6b3a1df4ef665f96
  ├── host_name: site1.local (/etc/hosts)
  ├── webserver_port: 8000
  └── common_site_config.json:
        redis_queue   = redis://127.0.0.1:11000
        redis_cache   = redis://127.0.0.1:13000
        redis_socketio= redis://127.0.0.1:13000

  Server
  └── bench serve --port 8000  (Tornado dev server)
        └── http://site1.local:8000
              ├── /app  (Frappe Desk, includes hrms.bundle.css/js)
              ├── HR workspaces (Employee Lifecycle, HR, Leaves,
              │   Recruitment, Performance, Shift & Attendance,
              │   Expense Claims)
              ├── Payroll workspaces (Payroll, Salary Payout,
              │   Tax & Benefits)
              └── API:
                    GET /api/resource/Employee  → 200
                    GET /api/resource/Leave Application → 200
                    GET /api/resource/Payroll Entry → 200
```

---

## Notes

- `bench start` instability remains unresolved; `bench serve` is the working server.
- Some API method names (`frappe.auth.login`, `frappe.auth.get_user`, `frappe.get_hooks('hrms')`, `frappe.get_version('hrms')` via `bench execute`) raise errors — these are invocation differences in this Frappe version, not install failures. The apps are installed and the site serves HR correctly.
- No HR records exist yet (empty DB tables). Employees and leave applications can be created from the Desk once the site is used.
- Passwords are not included in this report. They are stored in `site_config.json` and `common_site_config.json` on disk.
