-- 1-04 주문과 고객을 이으면 몇 행인가
SELECT COUNT(*)
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey;
