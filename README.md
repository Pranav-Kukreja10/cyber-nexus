# Cyber Nexus

An AI-Assisted Cyber Threat Intelligence and Vulnerability Management Platform for Government Infrastructure — MySQL 8.x Database Implementation.

## Overview

Critical infrastructure sectors such as power grid, water treatment plant, and telecommunication network produce many security alerts each day, leading to alert fatigue and making vulnerability monitoring a hard task. The Cyber Nexus Database is a MySQL-based central repository to manage threat intelligence, incident handling, and audit process all at once. The database was created using EER modeling and normalized up to BCNF level with 22 tables and 27 foreign keys. Specialization concept has been used to distinguish between general employees and technical analysts so that only analysts are allowed to triage events, manage incidents, and record mitigation actions. Major attributes include storage of AI-based detection model metadata to assist in filtering out false positives, mapping alerts with IOCs and threat actors, auditing compliance of facilities, and creation of eight MySQL stored programs (triggers, procedures, functions, and cursors).

## Project Information

| Field | Details |
| :--- | :--- |
| **Student Name** | Pranav Kukreja |
| **Roll No.** | 2510993083 |
| **Section** | 3G8 |
| **Course** | 24CSE0209 — Database Management Systems |
| **Domain** | AI-Assisted Cyber Threat Intelligence & Vulnerability Management for Critical Infrastructure |
| **Database Engine** | MySQL 8.x (`cyber_nexus` schema) |

## Repository Structure

```text
cyber-nexus-dbms/
├── .gitignore
├── README.md
├── docs/
│   ├── Phase1_Case_Study.pdf
│   ├── Phase2_ER_Modeling_and_Schema.pdf
│   ├── Phase3_Normalization_and_Implementation.pdf
│   └── Phase4_MySQL_Stored_Programs.pdf
└── sql/
    ├── full_setup.sql
    ├── 01_schema/
    │   └── create_tables.sql
    ├── 02_seed_data/
    │   └── insert_sample_data.sql
    ├── 03_queries/
    │   ├── schema_verification.sql
    │   ├── constraint_tests.sql
    │   └── join_queries.sql
    ├── 04_stored_programs/
    │   ├── triggers/
    │   │   ├── trg_guard_event_update.sql
    │   │   └── trg_sync_incident_mitigation.sql
    │   ├── procedures/
    │   │   ├── escalate_event_to_incident.sql
    │   │   └── file_vulnerability_report.sql
    │   ├── functions/
    │   │   ├── get_model_noise_rate.sql
    │   │   └── get_sensor_last_active.sql
    │   └── cursors/
    │       ├── list_open_incidents.sql
    │       └── assign_failed_audits.sql
    └── 05_tests/
        ├── test_trg_guard_event_update.sql
        ├── test_trg_sync_incident_mitigation.sql
        ├── test_escalate_event_to_incident.sql
        ├── test_file_vulnerability_report.sql
        ├── test_get_model_noise_rate.sql
        ├── test_get_sensor_last_active.sql
        ├── test_list_open_incidents.sql
        └── test_assign_failed_audits.sql
```

## Database Architecture

### 22 Normalized Relations (1NF to BCNF)

1. `SECTOR`
2. `FACILITY`
3. `SENSOR`
4. `DETECTION_MODEL`
5. `SENSOR_DETECTION_MODEL`
6. `PERSON`
7. `GENERAL_STAFF`
8. `TECHNICAL_ANALYST`
9. `INCIDENT`
10. `SECURITY_EVENT`
11. `ALERT`
12. `VULNERABILITY_REPORT`
13. `TRIAGE_DECISION`
14. `MITIGATION_ACTION`
15. `THREAT_ACTOR`
16. `THREAT_ACTOR_TTP`
17. `INCIDENT_THREAT_ACTOR`
18. `THREAT_INTEL_FEED`
19. `IOC`
20. `ALERT_IOC`
21. `COMPLIANCE_STANDARD`
22. `COMPLIANCE_AUDIT`

### 8 MySQL Stored Programs (Phase 4)

| Type | Program Name | Tables Involved | Purpose |
| :--- | :--- | :--- | :--- |
| Trigger | `trg_guard_event_update` | `SECURITY_EVENT` | Blocks invalid `event_type` edits, rollbacks to `pending`, and unconfirmed incident links |
| Trigger | `trg_sync_incident_mitigation` | `MITIGATION_ACTION`, `INCIDENT` | Auto-updates `INCIDENT.status` on mitigation inserts and blocks edits on resolved incidents |
| Procedure | `escalate_event_to_incident` | `INCIDENT`, `SECURITY_EVENT`, `TECHNICAL_ANALYST` | Escalates a confirmed event into a new incident with optional analyst auto-assignment and rollback |
| Procedure | `file_vulnerability_report` | `SECURITY_EVENT`, `VULNERABILITY_REPORT`, `GENERAL_STAFF` | Atomically inserts linked superclass and subclass vulnerability report records for General Staff |
| Function | `get_model_noise_rate` | `DETECTION_MODEL`, `ALERT`, `TRIAGE_DECISION` | Calculates triaged alert noise percentage for a detection model with divide-by-zero handling |
| Function | `get_sensor_last_active` | `SENSOR`, `ALERT`, `SECURITY_EVENT` | Computes derived `last_active_timestamp` for a sensor from its latest alert |
| Cursor | `list_open_incidents` | `INCIDENT` | Iterates over open (`accepted` / `in_progress`) incidents to produce a formatted summary |
| Cursor | `assign_failed_audits` | `COMPLIANCE_AUDIT`, `TECHNICAL_ANALYST` | Assigns a Technical Analyst to unreviewed failed audits using the 3-column composite key |

## Quick Start (MySQL 8.x)

### Option 1: One-Step Full Setup

```bash
mysql -u root -p < sql/full_setup.sql
```

### Option 2: Modular Execution Order

```bash
mysql -u root -p < sql/01_schema/create_tables.sql
mysql -u root -p < sql/02_seed_data/insert_sample_data.sql
mysql -u root -p < sql/03_queries/schema_verification.sql
mysql -u root -p < sql/03_queries/join_queries.sql
mysql -u root -p < sql/04_stored_programs/triggers/trg_guard_event_update.sql
mysql -u root -p < sql/04_stored_programs/triggers/trg_sync_incident_mitigation.sql
mysql -u root -p < sql/04_stored_programs/procedures/escalate_event_to_incident.sql
mysql -u root -p < sql/04_stored_programs/procedures/file_vulnerability_report.sql
mysql -u root -p < sql/04_stored_programs/functions/get_model_noise_rate.sql
mysql -u root -p < sql/04_stored_programs/functions/get_sensor_last_active.sql
mysql -u root -p < sql/04_stored_programs/cursors/list_open_incidents.sql
mysql -u root -p < sql/04_stored_programs/cursors/assign_failed_audits.sql
```

> Note: `sql/03_queries/constraint_tests.sql` and test scripts in `sql/05_tests/` contain negative test cases that intentionally trigger MySQL constraint/trigger errors (`Error 3819`, `Error 1451`, `Error 1644`). Run them statement-by-statement in MySQL Workbench or with `mysql --force`.
