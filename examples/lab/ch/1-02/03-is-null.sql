-- 1-02 고객이 비어 있는 주문을 IS NULL 로 찾기
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey IS NULL;
