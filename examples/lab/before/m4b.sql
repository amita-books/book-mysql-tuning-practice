-- m4b 고치기 전 — 1998년 6월 이후 주문에 Brand#22 부품을 넣은 공급자
SELECT DISTINCT s.s_suppkey, s.s_name
  FROM supplier s
  JOIN lineitem l ON l.l_suppkey  = s.s_suppkey
  JOIN orders   o ON o.o_orderkey = l.l_orderkey
  JOIN part     p ON p.p_partkey  = l.l_partkey
 WHERE p.p_brand = 'Brand#22'
   AND o.o_orderdate >= '1998-06-01'
 ORDER BY s.s_suppkey;
