-- 4-01 나라 7 고객 중 주문이 한 건이라도 있는 고객 수
SELECT COUNT(*)
  FROM customer c
 WHERE c.c_nationkey = 7
   AND EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey);
