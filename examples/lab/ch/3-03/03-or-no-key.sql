-- 3-03 주문 키를 빼고 고른 경우: OR
SELECT c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
    OR o.o_orderno = '0001234567'
 ORDER BY o.o_orderdate;
