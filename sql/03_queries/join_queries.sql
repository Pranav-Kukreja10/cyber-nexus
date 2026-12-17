USE cyber_nexus;

SELECT se.event_id,
       se.severity,
       se.dateTime_reported,
       al.confidence_score AS alert_confidence,
       dm.model_family,
       dm.version_number,
       sn.sensor_id,
       sn.sensor_type,
       f.facility_name,
       f.city,
       f.state,
       sc.sector_name,
       sc.national_priority_level
FROM ALERT al
INNER JOIN SECURITY_EVENT se ON al.event_id = se.event_id
INNER JOIN SENSOR sn ON al.source_sensor_id = sn.sensor_id
INNER JOIN DETECTION_MODEL dm ON al.source_model_id = dm.model_id
INNER JOIN FACILITY f ON sn.facility_id = f.facility_id
INNER JOIN SECTOR sc ON f.sector_id = sc.sector_id;

SELECT i.incident_id,
       i.priority_level,
       i.status AS incident_status,
       p.name AS owner_analyst_name,
       ta.certification_level,
       ma.action_id,
       ma.method AS mitigation_method,
       ma.outcome AS mitigation_outcome,
       act.actor_alias,
       ita.confidence_score AS attribution_confidence,
       tat.ttp_code
FROM INCIDENT i
INNER JOIN TECHNICAL_ANALYST ta ON i.owner_analyst_id = ta.person_id
INNER JOIN PERSON p ON ta.person_id = p.person_id
LEFT JOIN MITIGATION_ACTION ma ON i.incident_id = ma.incident_id
LEFT JOIN INCIDENT_THREAT_ACTOR ita ON i.incident_id = ita.incident_id
LEFT JOIN THREAT_ACTOR act ON ita.actor_id = act.actor_id
LEFT JOIN THREAT_ACTOR_TTP tat ON act.actor_id = tat.actor_id;

SELECT ai.event_id AS alert_event_id,
       ai.match_confidence,
       ioc.ioc_type,
       ioc.value AS indicator_value,
       ioc.threat_level,
       tif.feed_name,
       tif.provider,
       tif.subscription_type
FROM ALERT_IOC ai
INNER JOIN ALERT a ON ai.event_id = a.event_id
INNER JOIN IOC ioc ON ai.ioc_id = ioc.ioc_id
INNER JOIN THREAT_INTEL_FEED tif ON ioc.feed_id = tif.feed_id;

SELECT s.sensor_id,
       s.sensor_type,
       f.facility_name,
       MAX(se.dateTime_reported) AS derived_last_active_timestamp
FROM SENSOR s
INNER JOIN FACILITY f ON s.facility_id = f.facility_id
LEFT JOIN ALERT a ON s.sensor_id = a.source_sensor_id
LEFT JOIN SECURITY_EVENT se ON a.event_id = se.event_id
GROUP BY s.sensor_id, s.sensor_type, f.facility_name;
