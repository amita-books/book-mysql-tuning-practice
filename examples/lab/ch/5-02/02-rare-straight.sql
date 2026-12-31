-- 5-02 고객 조건이 드물 때 (나라 7의 자동차 업종): STRAIGHT_JOIN
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_custkey, c.c_name
  FROM orders o
  STRAIGHT_JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND c.c_nationkey = 7
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
