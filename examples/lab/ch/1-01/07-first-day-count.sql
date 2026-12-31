-- 1-01 1992-01-01 에 들어온 주문은 몇 건인가
SELECT COUNT(*)
  FROM orders
 WHERE o_orderdate = '1992-01-01';
