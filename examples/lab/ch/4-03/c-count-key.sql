-- 4-03 후보 ㄷ: LEFT JOIN + GROUP BY, 주문 키를 셈
SELECT c.c_custkey, c.c_name,
       COUNT(o.o_orderkey) AS orders_n, MAX(o.o_orderdate) AS last_date
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
 GROUP BY c.c_custkey, c.c_name
 ORDER BY c.c_custkey;
