-- 3-03 주문 키를 빼고 고른 경우: UNION
SELECT c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
UNION
SELECT c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0001234567'
 ORDER BY o_orderdate;
