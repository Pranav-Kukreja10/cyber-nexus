USE cyber_nexus;

SELECT model_id, model_family, get_model_noise_rate(model_id) AS noise_rate_pct
FROM DETECTION_MODEL;

SELECT get_model_noise_rate(999) AS invalid_model_test;
