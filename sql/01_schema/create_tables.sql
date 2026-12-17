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
