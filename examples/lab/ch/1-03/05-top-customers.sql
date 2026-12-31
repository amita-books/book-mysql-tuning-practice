-- 1-03 주문이 가장 많은 고객 다섯 명
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY orders_n DESC, o_custkey
 LIMIT 5;
