USE cyber_nexus;

INSERT INTO COMPLIANCE_AUDIT VALUES
(103, 11, 1, '2026-11-01', 'fail', 'NCIIPC Audit Team', '2027-11-01', NULL),
(102, 12, 1, '2026-11-10', 'fail', 'STQC Audit Directorate', '2027-02-10', NULL);

CALL assign_failed_audits(1001);

CALL assign_failed_audits(1004);

SELECT facility_id, standard_id, audit_id, result, reviewed_by_analyst_id
FROM COMPLIANCE_AUDIT
WHERE result = 'fail';

CALL assign_failed_audits(1004);
