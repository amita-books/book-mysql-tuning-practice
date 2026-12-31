-- 09 답안 — 고객마다 인덱스를 거꾸로 1건만 읽습니다 (LATERAL + LIMIT 1)
-- o_custkey DESC는 MySQL이 인덱스 순서를 알아보게 하려고 넣었습니다 (4-01)
SELECT c.c_custkey, x.o_orderkey, x.o_orderdate, x.o_totalprice
  FROM customer c,
       LATERAL (SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice
                  FROM orders o
                 WHERE o.o_custkey = c.c_custkey
                 ORDER BY o.o_custkey DESC, o.o_orderdate DESC,
                          o.o_orderkey DESC
                 LIMIT 1) x
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
