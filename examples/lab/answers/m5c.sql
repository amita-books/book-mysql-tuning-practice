-- m5c 답안 — 공급자 번호로 먼저 묶어 5곳을 고른 뒤 정보를 붙입니다
SELECT s.s_suppkey, s.s_name, s.s_address, s.s_phone, t.qty
  FROM (SELECT l.l_suppkey, SUM(l.l_quantity) AS qty
          FROM lineitem l
          JOIN orders o ON o.o_orderkey = l.l_orderkey
         WHERE o.o_orderdate >= '1998-07-01'
         GROUP BY l.l_suppkey
         ORDER BY qty DESC, l.l_suppkey
         LIMIT 5) t
  JOIN supplier s ON s.s_suppkey = t.l_suppkey
 ORDER BY t.qty DESC, s.s_suppkey;
