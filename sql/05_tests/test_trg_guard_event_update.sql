USE cyber_nexus;

INSERT INTO SECURITY_EVENT (event_id, severity, status, dateTime_reported, description, event_type, incident_id)
VALUES (7004, 'High', 'pending', '2025-02-13 10:00:00', 'Suspicious outbound SMB scan from substation gateway', 'Alert', NULL);

UPDATE SECURITY_EVENT
SET incident_id = 9001
WHERE event_id = 7004;

UPDATE SECURITY_EVENT
SET event_type = 'VulnerabilityReport'
WHERE event_id = 7002;

UPDATE SECURITY_EVENT
SET status = 'pending'
WHERE event_id = 7002;

UPDATE SECURITY_EVENT
SET status = 'confirmed', incident_id = 9001
WHERE event_id = 7004;

SELECT event_id, severity, status, event_type, incident_id
FROM SECURITY_EVENT
WHERE event_id IN (7002, 7004);
