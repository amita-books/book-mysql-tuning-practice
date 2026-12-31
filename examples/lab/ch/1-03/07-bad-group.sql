-- 1-03 묶지 않은 열을 그대로 보여 달라고 하면
SELECT o_custkey, o_orderdate, COUNT(*)
  FROM orders
 GROUP BY o_custkey;
