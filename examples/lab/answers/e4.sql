-- e4 답안 — 날짜는 범위로 (3-01)
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate >= '1996-01-01'
   AND o_orderdate <  '1997-01-01'
   AND o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY o_custkey;
