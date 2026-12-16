# Frappe HRMS Local Setup Guide

## Overview
This document provides the local setup configuration for Frappe HRMS on Ubuntu 26.04.1 LTS.

## System Requirements
- **OS**: Ubuntu 26.04.1 LTS
- **User**: manju
- **Target**: http://site1.local:8000

## Services Installed

### MariaDB
- Version: 11.8.6
- Status: Running, TCP on 127.0.0.1
- Root password: rootpass

### Redis
- Version: 8.0.5
- Two instances:
  - Queue on port 11000
  - Cache/socketio on port 13000

### Python
- Version: 3.14.4
- Compatible with Frappe 15

### Node
- Version: 22.22.1
- Used for assets

### Bench
- Installed via pipx (uv)
- Path: /home/manju/frappe-bench

## Site Configuration

### Site: site1.local
- Hostname: site1.local (added to /etc/hosts)
- Database name: _6b3a1df4ef665f96
- Database password: set (native_password)
- Admin password: admin
- Webserver port: 8000

### Apps Installed
- Frappe: 15.130.1 (version-15)
- ERPNext: 15.129.0 (version-15)
- HRMS: 15.64.12 (version-15)

## Server Setup

### Working Server Command
```
bench serve --port 8000
```
- Runs as detached Tornado dev server
- Currently serving the site

### Note
- `bench start` has instability issues
- `bench serve` is the working server

## HR Modules

The following HR workspaces are available on the Desk:
- Employee Lifecycle (HR)
- HR
- Leaves (HR)
- Payroll (Payroll)
- Recruitment (HR)
- Performance (HR)
- Shift & Attendance (HR)
- Expense Claims (HR)
- Salary Payout (Payroll)
- Tax & Benefits (Payroll)

## HR Doctypes
- Employee (tabEmployee) - 0 records
- Leave Application (tabLeave Application) - 0 records
- Payroll Entry (tabPayroll Entry) - 0 records
- Salary Structure (tabSalary Structure) - 0 records
- Leave Type (tabLeave Type) - present
- Salary Structure Assignment (tabSalary Structure Assignment) - present

## API Endpoints
- GET /api/resource/Employee → 200, {"data":[]}
- GET /api/resource/Leave Application → 200, {"data":[]}
- GET /api/resource/Payroll Entry → 200, {"data":[]}

## Access
- HTTP access: http://site1.local:8000
- Login via: POST /api/method/frappe.auth.login
- Returns: {"message":"Logged In","home_page":"/app","full_name":"Administrator"}

## Workflow
1. Ensure all system dependencies are installed
2. Configure bench and site
3. Install required apps (Frappe, ERPNext, HRMS)
4. Start server with `bench serve --port 8000`
5. Access site at http://site1.local:8000
6. Create HR records (Employees, Leave Applications, Payroll Entries) from the Desk

## Troubleshooting
- If `bench start` fails, use `bench serve --port 8000` instead
- Verify Redis connections on ports 11000 and 13000
- Check MariaDB TCP connection on 127.0.0.1