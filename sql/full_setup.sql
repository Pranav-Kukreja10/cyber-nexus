CREATE DATABASE IF NOT EXISTS cyber_nexus;
USE cyber_nexus;

CREATE TABLE SECTOR (
    sector_id INT NOT NULL,
    sector_name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    national_priority_level VARCHAR(20) NOT NULL,
    CONSTRAINT pk_sector PRIMARY KEY (sector_id),
    CONSTRAINT uq_sector_name UNIQUE (sector_name),
    CONSTRAINT chk_sector_priority CHECK (national_priority_level IN ('Low', 'Medium', 'High', 'Critical'))
);

CREATE TABLE FACILITY (
    facility_id INT NOT NULL,
    facility_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode CHAR(6) NOT NULL,
    gps_coordinates VARCHAR(50) NULL,
    operational_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    commissioned_date DATE NOT NULL,
    sector_id INT NOT NULL,
    CONSTRAINT pk_facility PRIMARY KEY (facility_id),
    CONSTRAINT fk_facility_sector FOREIGN KEY (sector_id) REFERENCES SECTOR(sector_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_facility_status CHECK (operational_status IN ('Active', 'Maintenance', 'Decommissioned'))
);

CREATE TABLE SENSOR (
    sensor_id INT NOT NULL,
    sensor_type VARCHAR(50) NOT NULL,
    installation_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Online',
    facility_id INT NOT NULL,
    CONSTRAINT pk_sensor PRIMARY KEY (sensor_id),
    CONSTRAINT fk_sensor_facility FOREIGN KEY (facility_id) REFERENCES FACILITY(facility_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_sensor_status CHECK (status IN ('Online', 'Offline', 'Faulty'))
);

CREATE TABLE DETECTION_MODEL (
    model_id INT NOT NULL,
    model_family VARCHAR(50) NOT NULL,
    version_number VARCHAR(20) NOT NULL,
    deployed_date DATE NOT NULL,
    accuracy_score DECIMAL(5,2) NOT NULL,
    training_dataset_ref VARCHAR(255) NULL,
    CONSTRAINT pk_detection_model PRIMARY KEY (model_id),
    CONSTRAINT uq_model_family_ver UNIQUE (model_family, version_number),
    CONSTRAINT chk_model_accuracy CHECK (accuracy_score BETWEEN 0.00 AND 100.00)
);

CREATE TABLE SENSOR_DETECTION_MODEL (
    sensor_id INT NOT NULL,
    model_id INT NOT NULL,
    deployment_date DATE NOT NULL,
    active_status BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_sensor_model PRIMARY KEY (sensor_id, model_id),
    CONSTRAINT fk_sm_sensor FOREIGN KEY (sensor_id) REFERENCES SENSOR(sensor_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_sm_model FOREIGN KEY (model_id) REFERENCES DETECTION_MODEL(model_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE PERSON (
    person_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    date_joined DATE NOT NULL,
    person_type VARCHAR(20) NOT NULL,
    CONSTRAINT pk_person PRIMARY KEY (person_id),
    CONSTRAINT uq_person_email UNIQUE (contact_email),
    CONSTRAINT chk_person_type CHECK (person_type IN ('GeneralStaff', 'TechnicalAnalyst'))
);

CREATE TABLE GENERAL_STAFF (
    person_id INT NOT NULL,
    job_title VARCHAR(50) NOT NULL,
    assigned_facility_id INT NOT NULL,
    CONSTRAINT pk_general_staff PRIMARY KEY (person_id),
    CONSTRAINT fk_gs_person FOREIGN KEY (person_id) REFERENCES PERSON(person_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_gs_facility FOREIGN KEY (assigned_facility_id) REFERENCES FACILITY(facility_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE TECHNICAL_ANALYST (
    person_id INT NOT NULL,
    certification_level VARCHAR(50) NOT NULL,
    specialization_area VARCHAR(50) NOT NULL,
    years_of_experience INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_technical_analyst PRIMARY KEY (person_id),
    CONSTRAINT fk_ta_person FOREIGN KEY (person_id) REFERENCES PERSON(person_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_ta_experience CHECK (years_of_experience >= 0)
);

CREATE TABLE INCIDENT (
    incident_id INT NOT NULL,
    opened_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    priority_level VARCHAR(20) NOT NULL,
    owner_analyst_id INT NOT NULL,
    CONSTRAINT pk_incident PRIMARY KEY (incident_id),
    CONSTRAINT fk_incident_analyst FOREIGN KEY (owner_analyst_id) REFERENCES TECHNICAL_ANALYST(person_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_incident_status CHECK (status IN ('accepted', 'in_progress', 'resolved', 'failed')),
    CONSTRAINT chk_incident_priority CHECK (priority_level IN ('Low', 'Medium', 'High', 'Critical'))
);

CREATE TABLE SECURITY_EVENT (
    event_id INT NOT NULL,
    severity VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    dateTime_reported DATETIME NOT NULL,
    description TEXT NULL,
    event_type VARCHAR(25) NOT NULL,
    incident_id INT NULL,
    CONSTRAINT pk_security_event PRIMARY KEY (event_id),
    CONSTRAINT fk_event_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT(incident_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_event_severity CHECK (severity IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT chk_event_status CHECK (status IN ('pending', 'noise', 'confirmed')),
    CONSTRAINT chk_event_type CHECK (event_type IN ('Alert', 'VulnerabilityReport'))
);

CREATE TABLE ALERT (
    event_id INT NOT NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    source_sensor_id INT NOT NULL,
    source_model_id INT NOT NULL,
    CONSTRAINT pk_alert PRIMARY KEY (event_id),
    CONSTRAINT fk_alert_event FOREIGN KEY (event_id) REFERENCES SECURITY_EVENT(event_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_alert_sensor FOREIGN KEY (source_sensor_id) REFERENCES SENSOR(sensor_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_alert_model FOREIGN KEY (source_model_id) REFERENCES DETECTION_MODEL(model_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_alert_confidence CHECK (confidence_score BETWEEN 0.00 AND 100.00)
);

CREATE TABLE VULNERABILITY_REPORT (
    event_id INT NOT NULL,
    affected_component VARCHAR(100) NOT NULL,
    reported_by_staff_id INT NOT NULL,
    CONSTRAINT pk_vulnerability_report PRIMARY KEY (event_id),
    CONSTRAINT fk_vr_event FOREIGN KEY (event_id) REFERENCES SECURITY_EVENT(event_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_vr_staff FOREIGN KEY (reported_by_staff_id) REFERENCES GENERAL_STAFF(person_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE TRIAGE_DECISION (
    event_id INT NOT NULL,
    decision_id INT NOT NULL,
    reviewed_by_source VARCHAR(20) NOT NULL,
    analyst_id INT NULL,
    decision VARCHAR(20) NOT NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    decision_timestamp DATETIME NOT NULL,
    CONSTRAINT pk_triage_decision PRIMARY KEY (event_id, decision_id),
    CONSTRAINT uq_triage_event UNIQUE (event_id),
    CONSTRAINT fk_td_event FOREIGN KEY (event_id) REFERENCES SECURITY_EVENT(event_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_td_analyst FOREIGN KEY (analyst_id) REFERENCES TECHNICAL_ANALYST(person_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_td_source CHECK (reviewed_by_source IN ('AI', 'TechnicalAnalyst')),
    CONSTRAINT chk_td_decision CHECK (decision IN ('noise', 'confirmed')),
    CONSTRAINT chk_td_confidence CHECK (confidence_score BETWEEN 0.00 AND 100.00)
);

CREATE TABLE MITIGATION_ACTION (
    action_id INT NOT NULL,
    incident_id INT NOT NULL,
    executed_by_analyst_id INT NOT NULL,
    action_taken TEXT NULL,
    method VARCHAR(100) NOT NULL,
    date_completed DATETIME NULL,
    outcome VARCHAR(20) NOT NULL,
    failure_reason TEXT NULL,
    CONSTRAINT pk_mitigation_action PRIMARY KEY (action_id),
    CONSTRAINT fk_ma_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT(incident_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ma_analyst FOREIGN KEY (executed_by_analyst_id) REFERENCES TECHNICAL_ANALYST(person_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ma_outcome CHECK (outcome IN ('resolved', 'failed')),
    CONSTRAINT chk_ma_outcome_rules CHECK ((outcome = 'failed' AND failure_reason IS NOT NULL) OR (outcome = 'resolved' AND action_taken IS NOT NULL AND date_completed IS NOT NULL))
);

CREATE TABLE THREAT_ACTOR (
    actor_id INT NOT NULL,
    actor_alias VARCHAR(100) NOT NULL,
    origin_region VARCHAR(50) NULL,
    first_observed_date DATE NULL,
    last_observed_date DATE NULL,
    CONSTRAINT pk_threat_actor PRIMARY KEY (actor_id),
    CONSTRAINT uq_actor_alias UNIQUE (actor_alias),
    CONSTRAINT chk_actor_dates CHECK (last_observed_date IS NULL OR first_observed_date IS NULL OR last_observed_date >= first_observed_date)
);

CREATE TABLE THREAT_ACTOR_TTP (
    actor_id INT NOT NULL,
    ttp_code VARCHAR(100) NOT NULL,
    CONSTRAINT pk_threat_actor_ttp PRIMARY KEY (actor_id, ttp_code),
    CONSTRAINT fk_ttp_actor FOREIGN KEY (actor_id) REFERENCES THREAT_ACTOR(actor_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE INCIDENT_THREAT_ACTOR (
    incident_id INT NOT NULL,
    actor_id INT NOT NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    CONSTRAINT pk_incident_threat_actor PRIMARY KEY (incident_id, actor_id),
    CONSTRAINT fk_ita_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT(incident_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ita_actor FOREIGN KEY (actor_id) REFERENCES THREAT_ACTOR(actor_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_ita_confidence CHECK (confidence_score BETWEEN 0.00 AND 100.00)
);

CREATE TABLE THREAT_INTEL_FEED (
    feed_id INT NOT NULL,
    feed_name VARCHAR(100) NOT NULL,
    provider VARCHAR(100) NOT NULL,
    subscription_type VARCHAR(20) NOT NULL,
    last_synced_date DATETIME NULL,
    CONSTRAINT pk_threat_intel_feed PRIMARY KEY (feed_id),
    CONSTRAINT uq_feed_name UNIQUE (feed_name),
    CONSTRAINT chk_feed_sub_type CHECK (subscription_type IN ('Free', 'Commercial', 'Government'))
);

CREATE TABLE IOC (
    ioc_id INT NOT NULL,
    ioc_type VARCHAR(20) NOT NULL,
    value VARCHAR(255) NOT NULL,
    first_seen_date DATE NOT NULL,
    threat_level VARCHAR(20) NOT NULL,
    feed_id INT NOT NULL,
    CONSTRAINT pk_ioc PRIMARY KEY (ioc_id),
    CONSTRAINT uq_ioc_type_value UNIQUE (ioc_type, value),
    CONSTRAINT fk_ioc_feed FOREIGN KEY (feed_id) REFERENCES THREAT_INTEL_FEED(feed_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ioc_type CHECK (ioc_type IN ('IP', 'FileHash', 'Domain', 'URL')),
    CONSTRAINT chk_ioc_threat CHECK (threat_level IN ('Low', 'Medium', 'High', 'Critical'))
);

CREATE TABLE ALERT_IOC (
    event_id INT NOT NULL,
    ioc_id INT NOT NULL,
    match_confidence DECIMAL(5,2) NOT NULL,
    CONSTRAINT pk_alert_ioc PRIMARY KEY (event_id, ioc_id),
    CONSTRAINT fk_aioc_alert FOREIGN KEY (event_id) REFERENCES ALERT(event_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_aioc_ioc FOREIGN KEY (ioc_id) REFERENCES IOC(ioc_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_aioc_confidence CHECK (match_confidence BETWEEN 0.00 AND 100.00)
);

CREATE TABLE COMPLIANCE_STANDARD (
    standard_id INT NOT NULL,
    standard_name VARCHAR(100) NOT NULL,
    review_frequency VARCHAR(50) NOT NULL,
    CONSTRAINT pk_compliance_standard PRIMARY KEY (standard_id),
    CONSTRAINT uq_standard_name UNIQUE (standard_name)
);

CREATE TABLE COMPLIANCE_AUDIT (
    facility_id INT NOT NULL,
    standard_id INT NOT NULL,
    audit_id INT NOT NULL,
    audit_date DATE NOT NULL,
    result VARCHAR(20) NOT NULL,
    auditor_name VARCHAR(100) NOT NULL,
    next_due_date DATE NOT NULL,
    reviewed_by_analyst_id INT NULL,
    CONSTRAINT pk_compliance_audit PRIMARY KEY (facility_id, standard_id, audit_id),
    CONSTRAINT fk_ca_facility FOREIGN KEY (facility_id) REFERENCES FACILITY(facility_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ca_standard FOREIGN KEY (standard_id) REFERENCES COMPLIANCE_STANDARD(standard_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ca_analyst FOREIGN KEY (reviewed_by_analyst_id) REFERENCES TECHNICAL_ANALYST(person_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_ca_result CHECK (result IN ('pass', 'fail', 'conditional')),
    CONSTRAINT chk_ca_dates CHECK (next_due_date > audit_date)
);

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

DROP TRIGGER IF EXISTS trg_guard_event_update;
DROP TRIGGER IF EXISTS trg_sync_incident_mitigation;
DROP PROCEDURE IF EXISTS escalate_event_to_incident;
DROP PROCEDURE IF EXISTS file_vulnerability_report;
DROP FUNCTION IF EXISTS get_model_noise_rate;
DROP FUNCTION IF EXISTS get_sensor_last_active;
DROP PROCEDURE IF EXISTS list_open_incidents;
DROP PROCEDURE IF EXISTS assign_failed_audits;

DELIMITER $$

CREATE TRIGGER trg_guard_event_update
BEFORE UPDATE ON SECURITY_EVENT
FOR EACH ROW
BEGIN
    IF OLD.event_type <> NEW.event_type THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Cannot change event_type after the security event is created.';
    END IF;

    IF OLD.status IN ('noise', 'confirmed') AND NEW.status = 'pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: A triaged security event cannot be reverted to pending.';
    END IF;

    IF NEW.incident_id IS NOT NULL AND NEW.status <> 'confirmed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Only confirmed security events can be linked to an incident.';
    END IF;
END $$

CREATE TRIGGER trg_sync_incident_mitigation
AFTER INSERT ON MITIGATION_ACTION
FOR EACH ROW
BEGIN
    DECLARE v_inc_status VARCHAR(20);

    SELECT status INTO v_inc_status
    FROM INCIDENT
    WHERE incident_id = NEW.incident_id;

    IF v_inc_status = 'resolved' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Cannot log mitigation action because the incident is already resolved.';
    END IF;

    IF NEW.outcome = 'resolved' THEN
        UPDATE INCIDENT
        SET status = 'resolved'
        WHERE incident_id = NEW.incident_id;
    ELSEIF NEW.outcome = 'failed' AND v_inc_status = 'accepted' THEN
        UPDATE INCIDENT
        SET status = 'in_progress'
        WHERE incident_id = NEW.incident_id;
    END IF;
END $$

CREATE PROCEDURE escalate_event_to_incident(
    IN    p_event_id INT,
    IN    p_priority VARCHAR(20),
    INOUT p_analyst_id INT,
    OUT   p_inc_id INT,
    OUT   p_msg VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_inc_id = NULL;
        SET p_msg = 'Error: Invalid event status, priority, or analyst. Rolled back.';
    END;

    IF p_analyst_id IS NULL THEN
        SELECT MIN(person_id) INTO p_analyst_id FROM TECHNICAL_ANALYST;
    END IF;

    START TRANSACTION;
        SELECT COALESCE(MAX(incident_id), 9000) + 1 INTO p_inc_id FROM INCIDENT;

        INSERT INTO INCIDENT (incident_id, opened_date, status, priority_level, owner_analyst_id)
        VALUES (p_inc_id, NOW(), 'accepted', p_priority, p_analyst_id);

        UPDATE SECURITY_EVENT
        SET incident_id = p_inc_id
        WHERE event_id = p_event_id AND incident_id IS NULL;

        IF ROW_COUNT() = 0 THEN
            ROLLBACK;
            SET p_inc_id = NULL;
            SET p_msg = 'Error: Event not found or already escalated.';
        ELSE
            COMMIT;
            SET p_msg = CONCAT('Success: Incident ', p_inc_id, ' assigned to Analyst ', p_analyst_id);
        END IF;
END $$

CREATE PROCEDURE file_vulnerability_report(
    IN  p_staff_id INT,
    IN  p_severity VARCHAR(20),
    IN  p_desc TEXT,
    IN  p_component VARCHAR(100),
    OUT p_new_event_id INT,
    OUT p_msg VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_event_id = NULL;
        SET p_msg = 'Error: Invalid staff ID or severity. Rolled back.';
    END;

    START TRANSACTION;
        SELECT COALESCE(MAX(event_id), 7000) + 1 INTO p_new_event_id
        FROM SECURITY_EVENT;

        INSERT INTO SECURITY_EVENT (event_id, severity, status, dateTime_reported, description, event_type, incident_id)
        VALUES (p_new_event_id, p_severity, 'pending', NOW(), p_desc, 'VulnerabilityReport', NULL);

        INSERT INTO VULNERABILITY_REPORT (event_id, affected_component, reported_by_staff_id)
        VALUES (p_new_event_id, p_component, p_staff_id);
    COMMIT;

    SET p_msg = CONCAT('Success: Filed report with event_id ', p_new_event_id);
END $$

CREATE FUNCTION get_model_noise_rate(p_model_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_noise INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1.00;

    SELECT COUNT(*) INTO v_exists
    FROM DETECTION_MODEL
    WHERE model_id = p_model_id;

    IF v_exists = 0 THEN
        RETURN -1.00;
    END IF;

    SELECT COUNT(*), SUM(CASE WHEN td.decision = 'noise' THEN 1 ELSE 0 END)
    INTO v_total, v_noise
    FROM ALERT a
    JOIN TRIAGE_DECISION td ON a.event_id = td.event_id
    WHERE a.source_model_id = p_model_id;

    IF v_total = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND((v_noise / v_total) * 100, 2);
END $$

CREATE FUNCTION get_sensor_last_active(p_sensor_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_last_time DATETIME;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'Error';

    SELECT COUNT(*) INTO v_exists
    FROM SENSOR
    WHERE sensor_id = p_sensor_id;

    IF v_exists = 0 THEN
        RETURN 'Invalid Sensor ID';
    END IF;

    SELECT MAX(se.dateTime_reported) INTO v_last_time
    FROM ALERT a
    JOIN SECURITY_EVENT se ON a.event_id = se.event_id
    WHERE a.source_sensor_id = p_sensor_id;

    IF v_last_time IS NULL THEN
        RETURN 'No Activity Yet';
    END IF;

    RETURN DATE_FORMAT(v_last_time, '%Y-%m-%d %H:%i:%s');
END $$

CREATE PROCEDURE list_open_incidents()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_priority VARCHAR(20);
    DECLARE v_report TEXT DEFAULT '';

    DECLARE cur_inc CURSOR FOR
        SELECT incident_id, priority_level
        FROM INCIDENT
        WHERE status IN ('accepted', 'in_progress');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Error: Could not fetch open incidents.' AS error_msg;

    OPEN cur_inc;
    inc_loop: LOOP
        FETCH cur_inc INTO v_id, v_priority;
        IF v_done = 1 THEN LEAVE inc_loop; END IF;

        SET v_report = CONCAT(v_report, 'Incident ', v_id, ' (', v_priority, '); ');
    END LOOP;
    CLOSE cur_inc;

    SELECT IF(v_report = '', 'No open incidents.', v_report) AS open_incidents_report;
END $$

CREATE PROCEDURE assign_failed_audits(IN p_analyst_id INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_fac_id, v_std_id, v_aud_id INT;
    DECLARE v_count INT DEFAULT 0;

    DECLARE cur_audits CURSOR FOR
        SELECT facility_id, standard_id, audit_id
        FROM COMPLIANCE_AUDIT
        WHERE result = 'fail' AND reviewed_by_analyst_id IS NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Error: Invalid Technical Analyst ID.' AS error_msg;

    OPEN cur_audits;
    audit_loop: LOOP
        FETCH cur_audits INTO v_fac_id, v_std_id, v_aud_id;
        IF v_done = 1 THEN LEAVE audit_loop; END IF;

        UPDATE COMPLIANCE_AUDIT
        SET reviewed_by_analyst_id = p_analyst_id
        WHERE facility_id = v_fac_id
          AND standard_id = v_std_id
          AND audit_id = v_aud_id;

        SET v_count = v_count + 1;
    END LOOP;
    CLOSE cur_audits;

    SELECT CONCAT('Assigned Analyst ', p_analyst_id, ' to ', v_count, ' failed audit(s).') AS summary;
END $$

DELIMITER ;
