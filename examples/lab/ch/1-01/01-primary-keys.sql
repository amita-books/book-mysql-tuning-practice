-- 1-01 테이블마다 기본 키 열
SELECT table_name, column_name, ordinal_position
  FROM information_schema.key_column_usage
 WHERE table_schema = 'tpch'
   AND constraint_name = 'PRIMARY'
 ORDER BY table_name, ordinal_position;
