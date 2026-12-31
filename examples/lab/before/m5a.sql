-- m5a 고치기 전 — 공급자 123이 1998년 7월 이후 주문에 부품을 댄 적이 있는가
-- (앱은 count > 0 만 봄)
SELECT COUNT(*) > 0 AS has_row
  FROM lineitem l
  JOIN orders o ON o.o_orderkey = l.l_orderkey
 WHERE l.l_suppkey = 123
   AND o.o_orderdate >= '1998-07-01';
