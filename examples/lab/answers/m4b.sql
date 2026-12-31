-- m4b 답안 — "넣은 적이 있는가"를 EXISTS로 묻습니다
SELECT s.s_suppkey, s.s_name
  FROM supplier s
 WHERE EXISTS (SELECT 1
                 FROM lineitem l
                 JOIN orders   o ON o.o_orderkey = l.l_orderkey
                 JOIN part     p ON p.p_partkey  = l.l_partkey
                WHERE l.l_suppkey = s.s_suppkey
                  AND p.p_brand = 'Brand#22'
                  AND o.o_orderdate >= '1998-06-01')
 ORDER BY s.s_suppkey;
