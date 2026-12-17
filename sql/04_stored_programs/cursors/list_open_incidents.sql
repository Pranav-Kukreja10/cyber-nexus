USE cyber_nexus;

DROP PROCEDURE IF EXISTS list_open_incidents;

DELIMITER $$

CREATE PROCEDURE list_open_incidents()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_priority VARCHAR(20);
    DECLARE v_report TEXT DEFAULT '';

    DECLARE cur_inc CURSOR FOR
        SELECT incident_id, priority_level
        FROM INCIDENT
        WHERE status IN ('accepted', 'in_progress');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Error: Could not fetch open incidents.' AS error_msg;

    OPEN cur_inc;
    inc_loop: LOOP
        FETCH cur_inc INTO v_id, v_priority;
        IF v_done = 1 THEN LEAVE inc_loop; END IF;

        SET v_report = CONCAT(v_report, 'Incident ', v_id, ' (', v_priority, '); ');
    END LOOP;
    CLOSE cur_inc;

    SELECT IF(v_report = '', 'No open incidents.', v_report) AS open_incidents_report;
END $$

DELIMITER ;
