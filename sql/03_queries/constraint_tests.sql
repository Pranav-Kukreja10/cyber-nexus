USE cyber_nexus;

INSERT INTO MITIGATION_ACTION (action_id, incident_id, executed_by_analyst_id, action_taken, method, date_completed, outcome, failure_reason)
VALUES (8099, 9001, 1003, NULL, 'Test_Patch', NULL, 'failed', NULL);

DELETE FROM SECTOR
WHERE sector_id = 1;
