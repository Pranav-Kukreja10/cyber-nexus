USE cyber_nexus;

INSERT INTO SECTOR (sector_id, sector_name, description, national_priority_level) VALUES
(1, 'National Power Grid', 'High-voltage transmission and SCADA power substations', 'Critical'),
(2, 'Water Treatment & Supply', 'Municipal water purification and automated reservoir control', 'High'),
(3, 'Government Telecom Backbone', 'Optical fiber core network and sovereign data routing centers', 'Critical');

INSERT INTO FACILITY (facility_id, facility_name, city, state, pincode, gps_coordinates, operational_status, commissioned_date, sector_id) VALUES
(101, 'Northern Grid Substation Alpha', 'Chandigarh', 'Chandigarh', '160019', '30.7333N, 76.7794E', 'Active', '2021-04-15', 1),
(102, 'Sutlej Hydro Treatment Plant', 'Rajpura', 'Punjab', '140401', '30.4840N, 76.5940E', 'Active', '2022-08-10', 2),
(103, 'NIC Core Data Center North', 'New Delhi', 'Delhi', '110003', '28.6139N, 77.2090E', 'Active', '2020-01-20', 3);

INSERT INTO SENSOR (sensor_id, sensor_type, installation_date, status, facility_id) VALUES
(501, 'SCADA_PLC_Monitor', '2023-01-10', 'Online', 101),
(502, 'Network_IDS_Probe', '2023-03-22', 'Online', 102),
(503, 'Host_Telemetry_Agent', '2023-06-05', 'Online', 103);

INSERT INTO DETECTION_MODEL (model_id, model_family, version_number, deployed_date, accuracy_score, training_dataset_ref) VALUES
(201, 'IsolationForest-SCADA', 'v2.1.0', '2024-01-15', 96.45, 'CERT-IN-ICS-2024-CORPUS'),
(202, 'LSTM-PacketSequence', 'v1.4.2', '2024-03-01', 94.80, 'NCIIPC-NETFLOW-V4'),
(203, 'AutoEncoder-ZeroDay', 'v3.0.1', '2024-06-12', 98.10, 'GOV-SOC-TELEMETRY-2024');

INSERT INTO SENSOR_DETECTION_MODEL (sensor_id, model_id, deployment_date, active_status) VALUES
(501, 201, '2024-01-20', TRUE),
(501, 203, '2024-06-15', TRUE),
(502, 202, '2024-03-05', TRUE),
(503, 203, '2024-06-18', TRUE);

INSERT INTO PERSON (person_id, name, contact_email, department, date_joined, person_type) VALUES
(1001, 'Rajesh Sharma', 'rajesh.sharma@powergrid.gov.in', 'Substation Operations', '2021-05-01', 'GeneralStaff'),
(1002, 'Simran Kaur', 'simran.kaur@waterboard.gov.in', 'Plant Maintenance', '2022-09-12', 'GeneralStaff'),
(1003, 'Aarav Mittal', 'aarav.mittal@cert-in.gov.in', 'National SOC Threat Response', '2022-01-10', 'TechnicalAnalyst'),
(1004, 'Ananya Verma', 'ananya.verma@nciipc.gov.in', 'ICS Forensics & Mitigation', '2021-11-04', 'TechnicalAnalyst');

INSERT INTO GENERAL_STAFF (person_id, job_title, assigned_facility_id) VALUES
(1001, 'Senior SCADA Shift Engineer', 101),
(1002, 'Control Room Supervisor', 102);

INSERT INTO TECHNICAL_ANALYST (person_id, certification_level, specialization_area, years_of_experience) VALUES
(1003, 'CISSP / GIAC-GCIH', 'AI Threat Hunting & SCADA Forensics', 5),
(1004, 'CEH / OSCP', 'Network Intrusion & Malware Containment', 4);

INSERT INTO INCIDENT (incident_id, opened_date, status, priority_level, owner_analyst_id) VALUES
(9001, '2025-02-10 14:35:00', 'in_progress', 'Critical', 1003),
(9002, '2025-02-12 09:20:00', 'resolved', 'High', 1004);

INSERT INTO SECURITY_EVENT (event_id, severity, status, dateTime_reported, description, event_type, incident_id) VALUES
(7001, 'Critical', 'confirmed', '2025-02-10 14:20:00', 'Unauthorized Modbus coil write command detected on Transformer Relay 4', 'Alert', 9001),
(7002, 'Low', 'noise', '2025-02-11 11:05:00', 'Routine NTP time-sync burst flagged on boundary router', 'Alert', NULL),
(7003, 'High', 'confirmed', '2025-02-12 08:50:00', 'Unpatched CVE-2024-38063 buffer overflow in HMI Web Firmware v4.2', 'VulnerabilityReport', 9002);

INSERT INTO ALERT (event_id, confidence_score, source_sensor_id, source_model_id) VALUES
(7001, 97.80, 501, 201),
(7002, 42.15, 502, 202);

INSERT INTO VULNERABILITY_REPORT (event_id, affected_component, reported_by_staff_id) VALUES
(7003, 'Siemens SIMATIC WinCC HMI Firmware v4.2', 1001);

INSERT INTO TRIAGE_DECISION (event_id, decision_id, reviewed_by_source, analyst_id, decision, confidence_score, decision_timestamp) VALUES
(7001, 1, 'TechnicalAnalyst', 1003, 'confirmed', 99.00, '2025-02-10 14:30:00'),
(7002, 1, 'AI', NULL, 'noise', 95.50, '2025-02-11 11:05:10'),
(7003, 1, 'TechnicalAnalyst', 1004, 'confirmed', 98.00, '2025-02-12 09:15:00');

INSERT INTO MITIGATION_ACTION (action_id, incident_id, executed_by_analyst_id, action_taken, method, date_completed, outcome, failure_reason) VALUES
(8001, 9001, 1003, NULL, 'Automated_VLAN_Quarantine', NULL, 'failed', 'Legacy PLC firmware rejected dynamic ACL push over serial gateway'),
(8002, 9001, 1003, 'Isolated serial gateway segment via physical OT firewall rule', 'Manual_OT_Firewall_Airgap', '2025-02-10 16:10:00', 'resolved', NULL),
(8003, 9002, 1004, 'Applied signed vendor hotfix patch KB-5042 and restarted HMI service', 'Firmware_Patch', '2025-02-12 16:40:00', 'resolved', NULL);

INSERT INTO THREAT_ACTOR (actor_id, actor_alias, origin_region, first_observed_date, last_observed_date) VALUES
(301, 'VoltTyphoon-Grid', 'East Asia', '2021-06-01', '2025-02-10'),
(302, 'Sandworm-ICS', 'Eastern Europe', '2019-10-15', '2025-01-28');

INSERT INTO THREAT_ACTOR_TTP (actor_id, ttp_code) VALUES
(301, 'T0855 - Unauthorized Command Message'),
(301, 'T1190 - Exploit Public-Facing Application'),
(302, 'T0814 - Denial of Control');

INSERT INTO INCIDENT_THREAT_ACTOR (incident_id, actor_id, confidence_score) VALUES
(9001, 301, 91.50),
(9002, 302, 84.00);

INSERT INTO THREAT_INTEL_FEED (feed_id, feed_name, provider, subscription_type, last_synced_date) VALUES
(401, 'CERT-In National Critical Sector Feed', 'Indian Computer Emergency Response Team', 'Government', '2025-02-10 12:00:00'),
(402, 'NCIIPC OT-ISAC Threat Stream', 'National Critical Information Infrastructure Protection Centre', 'Government', '2025-02-11 06:00:00');

INSERT INTO IOC (ioc_id, ioc_type, value, first_seen_date, threat_level, feed_id) VALUES
(601, 'IP', '185.220.101.45', '2025-01-29', 'Critical', 401),
(602, 'FileHash', 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855', '2025-02-02', 'High', 402);

INSERT INTO ALERT_IOC (event_id, ioc_id, match_confidence) VALUES
(7001, 601, 98.25),
(7001, 602, 89.50);

INSERT INTO COMPLIANCE_STANDARD (standard_id, standard_name, review_frequency) VALUES
(11, 'ISO/IEC 27001:2022 Critical Infrastructure', 'Annual'),
(12, 'NCIIPC National SCADA Security Directive v3', 'Quarterly');

INSERT INTO COMPLIANCE_AUDIT (facility_id, standard_id, audit_id, audit_date, result, auditor_name, next_due_date, reviewed_by_analyst_id) VALUES
(101, 12, 1, '2025-01-15', 'fail', 'STQC Govt Audit Directorate', '2025-04-15', 1003),
(102, 11, 1, '2025-01-20', 'pass', 'CERT-In Empaneled Auditor', '2026-01-20', NULL);
