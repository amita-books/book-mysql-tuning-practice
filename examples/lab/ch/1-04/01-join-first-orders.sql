-- 1-04 주문 다섯 건과 그 고객의 이름
SELECT o.o_orderkey, o.o_orderdate, c.c_custkey, c.c_name
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderkey <= 5
 ORDER BY o.o_orderkey;
