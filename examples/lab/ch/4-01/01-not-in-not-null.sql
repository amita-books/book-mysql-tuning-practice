-- 4-01 NOT IN을 쓰되 서브쿼리에서 비어 있는 값을 뺀 경우
SELECT c_custkey, c_name
  FROM customer
 WHERE c_mktsegment = 'AUTOMOBILE'
   AND c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_custkey IS NOT NULL)
 ORDER BY c_custkey;
