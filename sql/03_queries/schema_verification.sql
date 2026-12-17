USE cyber_nexus;

SHOW TABLES FROM cyber_nexus;

SELECT COUNT(*) AS total_normalized_tables
FROM information_schema.tables
WHERE table_schema = 'cyber_nexus';

SELECT table_name, constraint_name, referenced_table_name
FROM information_schema.key_column_usage
WHERE table_schema = 'cyber_nexus'
  AND referenced_table_name IS NOT NULL
ORDER BY table_name;
