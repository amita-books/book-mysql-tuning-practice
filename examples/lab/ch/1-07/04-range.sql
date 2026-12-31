-- 1-07 범위로 찾고 금액을 더하기
SELECT SUM(o_totalprice)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
