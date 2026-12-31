-- e4 고치기 전 — 1996년 고객별 주문 수 (고객 번호와 건수만 내려받음)
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE YEAR(o_orderdate) = 1996
   AND o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY o_custkey;
