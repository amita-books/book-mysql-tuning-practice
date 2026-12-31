-- 5-03 1996년 3월: 주문 수 · 금액 합계 · 주문 줄 수 (줄 수를 주문마다 먼저 셈)
SELECT COUNT(*)            AS orders_n,
       SUM(o.o_totalprice) AS total,
       SUM(x.lines_n)      AS lines_n
  FROM orders o,
       LATERAL (SELECT COUNT(*) AS lines_n
                  FROM lineitem l
                 WHERE l.l_orderkey = o.o_orderkey) x
 WHERE o.o_orderdate >= '1996-03-01'
   AND o.o_orderdate <  '1996-04-01';
