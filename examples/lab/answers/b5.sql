-- b5 — 1부 확인 문제 5
-- 요구: 고객 7번이 지금까지 산 부품의 브랜드는 몇 가지인가요?
SELECT COUNT(DISTINCT p.p_brand) AS brands_n
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part p ON p.p_partkey = l.l_partkey
 WHERE o.o_custkey = 7;
