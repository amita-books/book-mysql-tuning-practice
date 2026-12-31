-- 4-02 DISTINCT를 빼면 몇 행인가
SELECT COUNT(*)
  FROM customer c
  JOIN orders   o ON o.o_custkey  = c.c_custkey
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part     p ON p.p_partkey  = l.l_partkey
 WHERE p.p_brand = 'Brand#13'
   AND o.o_orderdate >= '1998-07-01';
