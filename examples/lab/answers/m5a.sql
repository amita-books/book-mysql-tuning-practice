-- m5a 답안 — 하나만 찾으면 멈추는 EXISTS
SELECT EXISTS (SELECT 1
                 FROM lineitem l
                 JOIN orders o ON o.o_orderkey = l.l_orderkey
                WHERE l.l_suppkey = 123
                  AND o.o_orderdate >= '1998-07-01') AS has_row;
