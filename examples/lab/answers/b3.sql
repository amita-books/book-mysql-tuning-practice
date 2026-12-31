-- b3 — 1부 확인 문제 3
-- 요구: 건설(BUILDING) 업종 고객 중 주문이 한 건도 없는 고객은 몇 명인가요?
SELECT COUNT(*) AS no_order_customers
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'BUILDING'
   AND o.o_orderkey IS NULL;
