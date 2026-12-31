-- 2-03 고객별 주문 수 (파생 테이블 없이)
SELECT o_custkey, COUNT(*) AS n
  FROM orders
 WHERE o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY n DESC, o_custkey
 LIMIT 1;
