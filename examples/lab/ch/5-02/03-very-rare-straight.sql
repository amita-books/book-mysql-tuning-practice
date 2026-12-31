-- 5-02 맞는 고객이 한 명뿐일 때: STRAIGHT_JOIN
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_custkey, c.c_name
  FROM orders o
  STRAIGHT_JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND c.c_name = 'Customer#000000007'
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
