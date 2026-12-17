USE cyber_nexus;

DROP FUNCTION IF EXISTS get_sensor_last_active;

DELIMITER $$

CREATE FUNCTION get_sensor_last_active(p_sensor_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_last_time DATETIME;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'Error';

    SELECT COUNT(*) INTO v_exists
    FROM SENSOR
    WHERE sensor_id = p_sensor_id;

    IF v_exists = 0 THEN
        RETURN 'Invalid Sensor ID';
    END IF;

    SELECT MAX(se.dateTime_reported) INTO v_last_time
    FROM ALERT a
    JOIN SECURITY_EVENT se ON a.event_id = se.event_id
    WHERE a.source_sensor_id = p_sensor_id;

    IF v_last_time IS NULL THEN
        RETURN 'No Activity Yet';
    END IF;

    RETURN DATE_FORMAT(v_last_time, '%Y-%m-%d %H:%i:%s');
END $$

DELIMITER ;
