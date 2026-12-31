-- 1-04 주문이 없는 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE o.o_orderkey IS NULL;
