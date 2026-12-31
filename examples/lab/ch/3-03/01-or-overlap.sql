-- 3-03 두 조건에 다 맞는 주문이 있을 때: OR
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
    OR o.o_orderno = '0000123456'
 ORDER BY o.o_orderkey;
