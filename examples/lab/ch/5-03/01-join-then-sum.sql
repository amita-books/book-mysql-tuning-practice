-- 5-03 1996년 3월: 주문 수 · 금액 합계 · 주문 줄 수 (잇고 나서 집계)
SELECT COUNT(DISTINCT o.o_orderkey) AS orders_n,
       SUM(o.o_totalprice)          AS total,
       COUNT(*)                     AS lines_n
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderdate >= '1996-03-01'
   AND o.o_orderdate <  '1996-04-01';
