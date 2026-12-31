-- e3 답안 — 없음은 NOT EXISTS로 (4-01)
SELECT c.c_mktsegment, COUNT(*) AS customers_n
  FROM customer c
 WHERE NOT EXISTS (SELECT 1 FROM orders o
                    WHERE o.o_custkey = c.c_custkey
                      AND o.o_orderdate >= '1998-01-01')
 GROUP BY c.c_mktsegment
 ORDER BY c.c_mktsegment;
