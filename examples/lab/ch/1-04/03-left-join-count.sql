-- 1-04 고객을 기준으로 주문을 이으면 몇 행인가
SELECT COUNT(*)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey;
