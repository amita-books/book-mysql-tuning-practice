-- 6-01 보이지 않는 인덱스로 효과 재기 (실습 DB에서만 하세요)
-- 1. 보이지 않게 만듭니다
ALTER TABLE orders
  ADD INDEX idx_orders_clerk_date (o_clerk, o_orderdate) INVISIBLE;
-- 2. 그냥 보면 쓰지 않습니다
EXPLAIN SELECT COUNT(*) FROM orders
 WHERE o_clerk = 'Clerk#000000123' AND o_orderdate >= '1997-01-01';
-- 3. 내 세션에서만 보이게 켜고 다시 봅니다
SET SESSION optimizer_switch = 'use_invisible_indexes=on';
EXPLAIN SELECT COUNT(*) FROM orders
 WHERE o_clerk = 'Clerk#000000123' AND o_orderdate >= '1997-01-01';
-- 4. 인덱스 크기(페이지 수 × 16KB)
SELECT index_name, ROUND(stat_value * 16 / 1024, 1) AS size_mb
  FROM mysql.innodb_index_stats
 WHERE database_name = 'tpch' AND table_name = 'orders'
   AND stat_name = 'size'
 ORDER BY index_name;
