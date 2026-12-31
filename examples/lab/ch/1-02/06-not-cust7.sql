-- 1-02 고객 7번이 아닌 주문은 몇 건인가
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey <> 7;
