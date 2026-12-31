-- 4-03 후보 ㄹ: 주문을 고객마다 먼저 묶은 뒤 LEFT JOIN
SELECT c.c_custkey, c.c_name,
       COALESCE(x.orders_n, 0) AS orders_n, x.last_date
  FROM customer c
  LEFT JOIN (SELECT o_custkey, COUNT(*) AS orders_n,
                    MAX(o_orderdate) AS last_date
               FROM orders
              GROUP BY o_custkey) x ON x.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
