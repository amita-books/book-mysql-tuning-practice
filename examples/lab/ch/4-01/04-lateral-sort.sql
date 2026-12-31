-- 4-01 LATERAL의 ORDER BY에 o_custkey를 넣지 않은 경우 (노트의 답안 모양)
SELECT c.c_custkey, x.o_orderkey, x.o_orderdate, x.o_totalprice
  FROM customer c,
       LATERAL (SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice
                  FROM orders o
                 WHERE o.o_custkey = c.c_custkey
                 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
                 LIMIT 1) x
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
