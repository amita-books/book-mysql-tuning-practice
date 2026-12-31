-- m4c 고치기 전 — 나라 3 고객마다 1997년 주문 수 (없으면 0)
SELECT c.c_custkey, COUNT(o.o_orderkey) AS orders_n
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 3
   AND o.o_orderdate >= '1997-01-01'
   AND o.o_orderdate <  '1998-01-01'
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
