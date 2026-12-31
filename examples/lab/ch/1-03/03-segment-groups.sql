-- 1-03 업종별 고객 수
SELECT c_mktsegment, COUNT(*)
  FROM customer
 GROUP BY c_mktsegment
 ORDER BY c_mktsegment;
