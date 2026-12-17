USE cyber_nexus;

DROP TRIGGER IF EXISTS trg_guard_event_update;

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

DELIMITER ;
