-- 1-07 하루치 주문과 고객 이름
SELECT o.o_orderkey, c.c_name
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderdate = '1998-08-01';
