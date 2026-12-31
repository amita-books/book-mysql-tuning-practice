-- 1-07 범위로 찾고 세기만
SELECT COUNT(*)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
