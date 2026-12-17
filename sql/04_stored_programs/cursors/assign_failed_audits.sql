USE cyber_nexus;

DROP PROCEDURE IF EXISTS assign_failed_audits;

DELIMITER $$

CREATE PROCEDURE assign_failed_audits(IN p_analyst_id INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_fac_id, v_std_id, v_aud_id INT;
    DECLARE v_count INT DEFAULT 0;

    DECLARE cur_audits CURSOR FOR
        SELECT facility_id, standard_id, audit_id
        FROM COMPLIANCE_AUDIT
        WHERE result = 'fail' AND reviewed_by_analyst_id IS NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Error: Invalid Technical Analyst ID.' AS error_msg;

    OPEN cur_audits;
    audit_loop: LOOP
        FETCH cur_audits INTO v_fac_id, v_std_id, v_aud_id;
        IF v_done = 1 THEN LEAVE audit_loop; END IF;

        UPDATE COMPLIANCE_AUDIT
        SET reviewed_by_analyst_id = p_analyst_id
        WHERE facility_id = v_fac_id
          AND standard_id = v_std_id
          AND audit_id = v_aud_id;

        SET v_count = v_count + 1;
    END LOOP;
    CLOSE cur_audits;

    SELECT CONCAT('Assigned Analyst ', p_analyst_id, ' to ', v_count, ' failed audit(s).') AS summary;
END $$

DELIMITER ;
