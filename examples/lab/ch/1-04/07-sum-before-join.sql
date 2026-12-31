-- 1-04 1996년 3월 주문 금액 합계: 주문만으로
SELECT COUNT(*), SUM(o.o_totalprice)
  FROM orders o
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01';
