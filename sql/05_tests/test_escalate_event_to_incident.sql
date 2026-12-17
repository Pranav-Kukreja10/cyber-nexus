USE cyber_nexus;

INSERT INTO SECURITY_EVENT VALUES (7010, 'Critical', 'confirmed', NOW(), 'Unauthorized PLC upload', 'VulnerabilityReport', NULL);
INSERT INTO VULNERABILITY_REPORT VALUES (7010, 'Siemens PLC Interface', 1001);

SET @analyst = NULL;
CALL escalate_event_to_incident(7010, 'Critical', @analyst, @inc, @msg);
SELECT @analyst AS assigned_analyst, @inc AS incident_id, @msg AS message;

SET @analyst = 1003;
CALL escalate_event_to_incident(7002, 'High', @analyst, @inc, @msg);
SELECT @analyst AS assigned_analyst, @inc AS incident_id, @msg AS message;

SET @analyst = 1003;
CALL escalate_event_to_incident(7010, 'Critical', @analyst, @inc, @msg);
SELECT @analyst AS assigned_analyst, @inc AS incident_id, @msg AS message;
