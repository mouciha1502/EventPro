# EventPro — Event Management Platform (Sprint 1: Database)

**Organization:** Skyline Events Collective  
**Application Type:** Console-based application (database layer only in Sprint 1)  
**Target Database:** Microsoft SQL Server (`EventProDB`)  
**Sprint Scope:** Sprint 1 — Database Design, Schema, Sample Data, and Verification

---

## 1. Project Overview

**EventPro** is a structured, database-driven Event Management Platform designed for **Skyline Events Collective**, which organizes concerts, conferences, and community festivals across multiple venues.

Historically, ticket sales, venue capacity tracking, and vendor coordination were managed through disconnected ticketing widgets and spreadsheets. EventPro replaces those silos with a normalized relational database (`EventProDB`) that will power future sprints (OOP entity layer, service layer, reporting, concurrency, and a menu-driven Python console application).

> **Sprint 1 Scope Notice:** This repository currently implements **Sprint 1 (Database)** only. The Python package folders (`entity/`, `dao/`, `exception/`, `util/`, `main/`, `tests/`) are initialized and ready for Sprints 2–4, with **no business logic, services, reports, concurrency, database connectivity utilities, or console menus implemented yet**.

---

## 2. Project Objective (Sprint 1)

1. Set up the EventPro layered Python project structure and Git repository.
2. Design a normalized Entity-Relationship (ER) diagram matching the schema.
3. Create the `EventProDB` database and all six core tables in SQL Server.
4. Enforce primary keys, foreign keys, `UNIQUE`, `CHECK`, and `DEFAULT` constraints.
5. Seed realistic, deterministic, idempotent sample data (≥10 rows per table, ≥200 rows in `Ticket`).
6. Provide automated SQL constraint verification tests using `TRY/CATCH` and transaction rollbacks.
7. Generate a comprehensive SQL verification report confirming Sprint 1 compliance.
8. Document setup, execution, and verification steps for VS Code and SSMS.

---

## 3. Technology Stack

| Component | Technology |
|---|---|
| Programming Language | Python 3.13 (project structure prepared for Sprints 2–4) |
| Database | Microsoft SQL Server |
| DB Connectivity (future Sprint 4) | `pyodbc` (documented in `requirements.txt`, not required in Sprint 1) |
| IDE | Visual Studio Code |
| Database Management | SQL Server Management Studio (SSMS) |
| Version Control | Git and GitHub |

---

## 4. Software Prerequisites

To work with Sprint 1 on your machine, install:

1. **Microsoft SQL Server** (Express or Developer Edition)
2. **SQL Server Management Studio (SSMS)**
3. **Visual Studio Code** (recommended extensions: *Python*, *SQL Server (mssql)*)
4. **Python 3.13** (for upcoming Sprints 2–4)
5. **Git**

---

## 5. Folder Structure

```text
EventPro/
│
├── entity/
│   └── __init__.py               # Reserved for Sprint 2 (Entity classes)
│
├── dao/
│   └── __init__.py               # Reserved for Sprints 3–4 (Services & DAO)
│
├── exception/
│   └── __init__.py               # Reserved for Sprint 3 (Custom exceptions)
│
├── util/
│   └── __init__.py               # Reserved for Sprint 4 (PropertyUtil & DBConnection)
│
├── main/
│   └── __init__.py               # Reserved for Sprint 4 (Console MainModule)
│
├── tests/
│   └── __init__.py               # Reserved for Sprint 4 (Unit tests)
│
├── database/
│   ├── 01_create_database.sql    # Creates EventProDB (idempotent)
│   ├── 02_create_tables.sql      # Creates 6 tables in dependency order (idempotent)
│   ├── 03_insert_sample_data.sql # Seeds sample data (idempotent; 220 Ticket rows)
│   ├── 04_verify_constraints.sql # Tests PK, UQ, CK, DF, and FK constraints (rolled back)
│   └── 05_verification_report.sql# Outputs schema, counts, constraints & PASS/FAIL scorecard
│
├── docs/
│   └── EventPro_ER_Diagram.png   # ER diagram matching EventProDB schema
│
├── README.md                     # Sprint 1 documentation
├── .gitignore                    # Excludes cache, venv, secrets, and local DB files
└── requirements.txt              # Documents target Python version & future pyodbc dependency
```

---

## 6. SQL Server Database Setup

### Option A: Execute Scripts in SQL Server Management Studio (SSMS) — Recommended

1. Open **SQL Server Management Studio (SSMS)**.
2. Connect to your local SQL Server instance (for example, `localhost`, `.\SQLEXPRESS`, or `(localdb)\MSSQLLocalDB`) using Windows Authentication or your SQL login.
3. Run each SQL script **in exact numerical order** using **File → Open → File...**, then press **F5** (or click **Execute**):

| Step | Script | Purpose | Where to Check Output |
|---|---|---|---|
| 1 | `database/01_create_database.sql` | Creates `EventProDB` if missing and switches context to it | **Messages** tab |
| 2 | `database/02_create_tables.sql` | Creates all 6 tables with PK, FK, `UNIQUE`, `CHECK`, and `DEFAULT` constraints | **Messages** tab |
| 3 | `database/03_insert_sample_data.sql` | Inserts sample records into all 6 tables (safe to rerun without duplicates) | **Messages** tab |
| 4 | `database/04_verify_constraints.sql` | Executes PK, UQ, CK, DF, and FK tests inside rolled-back transactions | **Messages** tab |
| 5 | `database/05_verification_report.sql` | Displays table counts, constraint catalogs, orphan checks, and scorecard | **Results** tab |

4. In **Object Explorer**, right-click **Databases** → **Refresh** to see `EventProDB` and expand **Tables** to inspect all six tables, keys, and constraints.

### Option B: Execute Scripts with `sqlcmd` (Command Line)

If `sqlcmd` is installed on your machine, run from inside the `EventPro/` folder (replace `SERVER_NAME` with your instance, e.g. `localhost` or `.\SQLEXPRESS`):

```powershell
sqlcmd -S SERVER_NAME -E -i database\01_create_database.sql
sqlcmd -S SERVER_NAME -E -i database\02_create_tables.sql
sqlcmd -S SERVER_NAME -E -i database\03_insert_sample_data.sql
sqlcmd -S SERVER_NAME -E -i database\04_verify_constraints.sql
sqlcmd -S SERVER_NAME -E -i database\05_verification_report.sql
```

> **Note:** No database passwords or personal credentials are stored anywhere in this repository.

---

## 7. Database Table Descriptions

The `EventProDB` database contains **exactly six main tables**, created in dependency order:

1. `Venue` → 2. `Event` → 3. `Attendee` → 4. `Ticket` → 5. `Vendor` → 6. `VendorBooking`

### 7.1 `Venue`
| Column | Data Type | Constraints |
|---|---|---|
| `VenueID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_Venue`) |
| `VenueName` | `NVARCHAR(100)` | `NOT NULL` |
| `City` | `NVARCHAR(50)` | `NOT NULL` |
| `Capacity` | `INT` | `NOT NULL`, `CHECK (Capacity > 0)` (`CK_Venue_Capacity`) |

### 7.2 `Event`
| Column | Data Type | Constraints |
|---|---|---|
| `EventID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_Event`) |
| `EventName` | `NVARCHAR(150)` | `NOT NULL` |
| `VenueID` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES Venue(VenueID)` (`FK_Event_Venue`) |
| `EventDate` | `DATETIME2` | `NOT NULL` |
| `TicketsSold` | `INT` | `NOT NULL`, `DEFAULT 0` (`DF_Event_TicketsSold`) |
| `Status` | `NVARCHAR(20)` | `NOT NULL`, `DEFAULT 'Scheduled'` (`DF_Event_Status`) |

### 7.3 `Attendee`
| Column | Data Type | Constraints |
|---|---|---|
| `AttendeeID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_Attendee`) |
| `FirstName` | `NVARCHAR(50)` | `NOT NULL` |
| `LastName` | `NVARCHAR(50)` | `NOT NULL` |
| `Email` | `NVARCHAR(100)` | `NOT NULL`, `UNIQUE` (`UQ_Attendee_Email`) |

### 7.4 `Ticket`
| Column | Data Type | Constraints |
|---|---|---|
| `TicketID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_Ticket`) |
| `EventID` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES Event(EventID)` (`FK_Ticket_Event`) |
| `AttendeeID` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES Attendee(AttendeeID)` (`FK_Ticket_Attendee`) |
| `TicketType` | `NVARCHAR(30)` | `NOT NULL` |
| `Price` | `DECIMAL(10,2)` | `NOT NULL`, `CHECK (Price >= 0)` (`CK_Ticket_Price`) |
| `PurchaseDate` | `DATETIME2` | `NOT NULL` |

### 7.5 `Vendor`
| Column | Data Type | Constraints |
|---|---|---|
| `VendorID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_Vendor`) |
| `VendorName` | `NVARCHAR(100)` | `NOT NULL` |
| `ServiceType` | `NVARCHAR(50)` | `NOT NULL` |

### 7.6 `VendorBooking`
| Column | Data Type | Constraints |
|---|---|---|
| `BookingID` | `INT` | `IDENTITY(1,1)`, `NOT NULL`, `PRIMARY KEY` (`PK_VendorBooking`) |
| `EventID` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES Event(EventID)` (`FK_VendorBooking_Event`) |
| `VendorID` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES Vendor(VendorID)` (`FK_VendorBooking_Vendor`) |
| `BookingDate` | `DATE` | `NOT NULL` |
| `Cost` | `DECIMAL(10,2)` | `NOT NULL` |

### 7.7 Entity Relationships (5 Foreign Keys)

| Relationship | Cardinality | Implementation |
|---|---|---|
| `Venue` → `Event` | One-to-Many (1 : N) | `Event.VenueID` references `Venue.VenueID` (`FK_Event_Venue`) |
| `Event` → `Ticket` | One-to-Many (1 : N) | `Ticket.EventID` references `Event.EventID` (`FK_Ticket_Event`) |
| `Attendee` → `Ticket` | One-to-Many (1 : N) | `Ticket.AttendeeID` references `Attendee.AttendeeID` (`FK_Ticket_Attendee`) |
| `Event` → `VendorBooking` | One-to-Many (1 : N) | `VendorBooking.EventID` references `Event.EventID` (`FK_VendorBooking_Event`) |
| `Vendor` → `VendorBooking` | One-to-Many (1 : N) | `VendorBooking.VendorID` references `Vendor.VendorID` (`FK_VendorBooking_Vendor`) |

---

## 8. ER Diagram

![EventPro ER Diagram](docs/EventPro_ER_Diagram.png)

*Diagram file:* `docs/EventPro_ER_Diagram.png`

---

## 9. Sample Data Information

`database/03_insert_sample_data.sql` uses a deterministic, transaction-safe, idempotent seeding strategy:

- **No manual `IDENTITY_INSERT`:** Parent primary keys are generated automatically by SQL Server `IDENTITY(1,1)`.
- **Natural-key lookups:** Child tables resolve foreign keys via `INNER JOIN` on natural attributes (e.g., `(VenueName, City)`, `Email`, `EventName`, `VendorName`).
- **Safe to rerun:** Every `INSERT` uses `WHERE NOT EXISTS (...)`, so executing the script multiple times produces **zero duplicate records**.
- **Consistent counts:** `Event.TicketsSold` is synchronized with the actual seeded ticket count for each seeded event.

| Table | Seeded Rows | Minimum Required | Highlights |
|---|---:|---:|---|
| `Venue` | 10 | 10 | Realistic US venues (capacities 1,200 – 8,000) |
| `Event` | 12 | 10 | Concerts, conferences, festivals (`Completed`, `Scheduled`, `Cancelled`) |
| `Attendee` | 25 | 10 | Realistic names with unique email addresses |
| `Ticket` | **220** | **200** | Mix of `General Admission`, `VIP`, `Early Bird`, `Student`, and `Complimentary` (`0.00`) |
| `Vendor` | 12 | 10 | Audio/lighting, catering, security, staging, media, medical, logistics, etc. |
| `VendorBooking` | 18 | 10 | Realistic booking dates and costs across all 12 events & 12 vendors |

---

## 10. Constraint Verification & Report

### Running `04_verify_constraints.sql`

This script tests **21 checks** using `TRY/CATCH`, validates exact SQL Server error numbers (`2627`/`2601` for key/unique violations, `547` for check/FK violations), prints `[PASS]` or `[FAIL]` for each test, and **rolls back every test transaction** so no test rows remain in the database:

- **Primary Key:** valid insert succeeds; duplicate `VenueID` fails (Error `2627`).
- **Unique Constraint:** unique `Attendee.Email` succeeds; duplicate email fails (Error `2627`/`2601`).
- **Check Constraints:**
  - `Venue.Capacity`: `100` succeeds; `-10` fails; `0` fails (Error `547`).
  - `Ticket.Price`: `500.00` succeeds; `0.00` succeeds; `-100.00` fails (Error `547`).
- **Default Constraints:** inserting an `Event` without `TicketsSold` or `Status` sets `TicketsSold = 0` and `Status = 'Scheduled'`.
- **Foreign Keys:** valid and invalid IDs tested for all five relationships (`Event→Venue`, `Ticket→Event`, `Ticket→Attendee`, `VendorBooking→Event`, `VendorBooking→Vendor`).

> **Tip:** In SSMS, press `Ctrl + M` or click the **Messages** tab after running `04_verify_constraints.sql` to read every `[PASS]`/`[FAIL]` line and the final summary.

### Running `05_verification_report.sql`

Produces result sets showing:

1. Database name, report timestamp, table count, and foreign key count.
2. Row counts vs. minimum required for every table (`PASS`/`FAIL`).
3. Detailed `Ticket` summary (total count, zero-price tickets, min/max price, revenue, breakdown by `TicketType`).
4. Primary key definitions (`sys.key_constraints`).
5. Foreign key definitions and enabled status (`sys.foreign_keys`).
6. Unique constraints (`sys.key_constraints`).
7. Check constraints and expressions (`sys.check_constraints`).
8. Default constraints and expressions (`sys.default_constraints`).
9. Orphaned foreign key checks across all five relationships.
10. Overall Sprint 1 compliance scorecard (`PASS` / `FAIL`).

### Current Execution Status

- All SQL scripts, ER diagram mappings, data types, and dependency orders were statically reviewed against the **EventPro Case Study**.
- **Live SQL Server execution tests** (`01` through `05`) have **not yet been executed** in this authoring environment because Microsoft SQL Server / SSMS / `sqlcmd` are not installed on this machine. Run scripts `01` → `05` in SSMS (or via `sqlcmd`) against your SQL Server instance to execute and record live test results.

---

## 11. Sprint 1 Deliverables Checklist

- [x] Python project folder structure (`entity/`, `dao/`, `exception/`, `util/`, `main/`, `tests/`, `database/`, `docs/`)
- [x] `EventProDB` database creation script (`database/01_create_database.sql`)
- [x] Six table creation script in dependency order (`database/02_create_tables.sql`)
- [x] Five foreign key relationships implemented
- [x] Professional ER diagram matching SQL schema (`docs/EventPro_ER_Diagram.png`)
- [x] At least 10 sample records in every table (`database/03_insert_sample_data.sql`)
- [x] At least 200 `Ticket` records (220 seeded deterministically & idempotently)
- [x] Primary key verification script (`database/04_verify_constraints.sql`)
- [x] Unique constraint verification script (`database/04_verify_constraints.sql`)
- [x] Check constraint verification script (`database/04_verify_constraints.sql`)
- [x] Default constraint verification script (`database/04_verify_constraints.sql`)
- [x] Foreign key verification script (`database/04_verify_constraints.sql`)
- [x] Verification report script (`database/05_verification_report.sql`)
- [x] Beginner-friendly README documentation (`README.md`)
- [x] Git repository initialized with milestone commits
- [x] `sprint-1` Git tag created
- [ ] Live execution of SQL scripts `01`–`05` on Microsoft SQL Server (pending environment with SQL Server / SSMS)
