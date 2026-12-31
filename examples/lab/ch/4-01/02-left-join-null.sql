-- 4-01 LEFT JOIN으로 짝이 없는 고객을 찾는 경우 (1-04)
SELECT c.c_custkey, c.c_name
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND o.o_orderkey IS NULL
 ORDER BY c.c_custkey;
