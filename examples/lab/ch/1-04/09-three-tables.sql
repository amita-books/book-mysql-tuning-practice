-- 1-04 고객 7번의 1998년 주문에 든 부품
SELECT o.o_orderkey, l.l_linenumber, p.p_name, p.p_brand
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part p ON p.p_partkey = l.l_partkey
 WHERE o.o_custkey = 7
   AND o.o_orderdate >= '1998-01-01'
 ORDER BY o.o_orderkey, l.l_linenumber;
