-- 1-05 고객 1 ~ 6번의 주문 수를 SELECT 안의 쿼리로
SELECT c.c_custkey,
       (SELECT COUNT(*) FROM orders o WHERE o.o_custkey = c.c_custkey)
         AS orders_n
  FROM customer c
 WHERE c.c_custkey <= 6
 ORDER BY c.c_custkey;
