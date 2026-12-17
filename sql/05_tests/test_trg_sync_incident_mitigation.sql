USE cyber_nexus;

INSERT INTO INCIDENT (incident_id, opened_date, status, priority_level, owner_analyst_id)
VALUES (9003, '2025-02-13 11:00:00', 'accepted', 'High', 1003);

SELECT incident_id, status, priority_level
FROM INCIDENT
WHERE incident_id = 9003;

INSERT INTO MITIGATION_ACTION (action_id, incident_id, executed_by_analyst_id, action_taken, method, date_completed, outcome, failure_reason)
VALUES (8004, 9003, 1003, NULL, 'Firewall_Rule', NULL, 'failed', 'Gateway management port timed out during push');

SELECT incident_id, status
FROM INCIDENT
WHERE incident_id = 9003;

INSERT INTO MITIGATION_ACTION (action_id, incident_id, executed_by_analyst_id, action_taken, method, date_completed, outcome, failure_reason)
VALUES (8005, 9003, 1003, 'Blocked malicious IP range on perimeter OT firewall', 'Firewall_Rule', '2025-02-13 12:15:00', 'resolved', NULL);

SELECT incident_id, status
FROM INCIDENT
WHERE incident_id = 9003;

INSERT INTO MITIGATION_ACTION (action_id, incident_id, executed_by_analyst_id, action_taken, method, date_completed, outcome, failure_reason)
VALUES (8006, 9003, 1003, 'Redundant firewall reboot', 'Firewall_Rule', '2025-02-13 13:00:00', 'resolved', NULL);
