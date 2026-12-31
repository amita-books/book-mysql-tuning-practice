-- 1-04 1996년 3월 주문 금액 합계: 주문 줄과 이은 뒤
SELECT COUNT(*), SUM(o.o_totalprice)
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01';
