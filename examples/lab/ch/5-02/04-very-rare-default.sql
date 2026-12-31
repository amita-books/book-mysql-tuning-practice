-- 5-02 맞는 고객이 한 명뿐일 때: MySQL에 맡김
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_custkey, c.c_name
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND c.c_name = 'Customer#000000007'
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
