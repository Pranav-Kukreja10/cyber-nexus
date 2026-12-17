USE cyber_nexus;

SELECT incident_id, status, priority_level
FROM INCIDENT
WHERE status IN ('accepted', 'in_progress');

CALL list_open_incidents();
