-- 1-04 고객 1 ~ 6번의 주문 수 (주문이 없는 고객도)
SELECT c.c_custkey, COUNT(*), COUNT(o.o_orderkey)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_custkey <= 6
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
