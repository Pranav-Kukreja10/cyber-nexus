USE cyber_nexus;

SELECT sensor_id, sensor_type, get_sensor_last_active(sensor_id) AS last_active
FROM SENSOR;

SELECT get_sensor_last_active(999) AS invalid_sensor_test;
