-- 1-02 비어 있을 수 있는 열은 어디인가
SELECT table_name, column_name
  FROM information_schema.columns
 WHERE table_schema = 'tpch'
   AND is_nullable = 'YES'
 ORDER BY table_name, column_name;
