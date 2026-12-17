USE cyber_nexus;

DROP FUNCTION IF EXISTS get_model_noise_rate;

DELIMITER $$

CREATE FUNCTION get_model_noise_rate(p_model_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_noise INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1.00;

    SELECT COUNT(*) INTO v_exists
    FROM DETECTION_MODEL
    WHERE model_id = p_model_id;

    IF v_exists = 0 THEN
        RETURN -1.00;
    END IF;

    SELECT COUNT(*), SUM(CASE WHEN td.decision = 'noise' THEN 1 ELSE 0 END)
    INTO v_total, v_noise
    FROM ALERT a
    JOIN TRIAGE_DECISION td ON a.event_id = td.event_id
    WHERE a.source_model_id = p_model_id;

    IF v_total = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND((v_noise / v_total) * 100, 2);
END $$

DELIMITER ;
