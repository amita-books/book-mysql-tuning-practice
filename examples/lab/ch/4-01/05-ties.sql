-- 4-01 나라 7 고객 중 마지막 주문일에 주문이 두 건 이상인 고객
SELECT o.o_custkey, o.o_orderdate, COUNT(*) AS orders_n
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_nationkey = 7
   AND o.o_orderdate = (SELECT MAX(o2.o_orderdate) FROM orders o2
                         WHERE o2.o_custkey = o.o_custkey)
 GROUP BY o.o_custkey, o.o_orderdate
HAVING COUNT(*) > 1
 ORDER BY o.o_custkey;
