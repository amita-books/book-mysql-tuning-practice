-- 1-03 주문을 한 번이라도 한 고객은 몇 명인가
SELECT COUNT(DISTINCT o_custkey)
  FROM orders;
