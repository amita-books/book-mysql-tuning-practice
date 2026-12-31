-- 2-02 테이블마다 콜레이션
SELECT table_name, table_collation
  FROM information_schema.tables
 WHERE table_schema = 'tpch'
 ORDER BY table_name;
