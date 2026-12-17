USE cyber_nexus;

DROP PROCEDURE IF EXISTS escalate_event_to_incident;

DELIMITER $$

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

DELIMITER ;
