-- 1-03 고객별 주문 수: 앞의 세 묶음
SELECT o_custkey, COUNT(*)
  FROM orders
 GROUP BY o_custkey
 ORDER BY o_custkey
 LIMIT 3;
