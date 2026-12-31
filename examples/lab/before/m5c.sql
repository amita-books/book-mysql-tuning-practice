-- m5c 고치기 전 — 1998년 7월 이후 수량 합계 상위 공급자 5곳 (공급자 정보 포함)
SELECT s.s_suppkey, s.s_name, s.s_address, s.s_phone,
       SUM(l.l_quantity) AS qty
  FROM supplier s
  JOIN lineitem l ON l.l_suppkey  = s.s_suppkey
  JOIN orders   o ON o.o_orderkey = l.l_orderkey
 WHERE o.o_orderdate >= '1998-07-01'
 GROUP BY s.s_suppkey, s.s_name, s.s_address, s.s_phone
 ORDER BY qty DESC, s.s_suppkey
 LIMIT 5;
