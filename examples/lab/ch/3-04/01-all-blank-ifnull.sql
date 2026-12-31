-- 3-04 칸을 다 비운 경우: IFNULL로 쓴 쿼리
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey     = IFNULL(NULL, o_custkey)
   AND o_orderstatus = IFNULL(NULL, o_orderstatus);
