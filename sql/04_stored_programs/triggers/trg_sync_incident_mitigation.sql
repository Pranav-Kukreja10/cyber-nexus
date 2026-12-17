USE cyber_nexus;

DROP TRIGGER IF EXISTS trg_sync_incident_mitigation;

DELIMITER $$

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

DELIMITER ;
