-- 1-03 주문이 37건 이상인 고객
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE o_custkey IS NOT NULL
 GROUP BY o_custkey
HAVING COUNT(*) >= 37
 ORDER BY o_custkey;
