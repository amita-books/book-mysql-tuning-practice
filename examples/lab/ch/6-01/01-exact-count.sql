-- 6-01 정확한 건수가 꼭 필요한 경우 (5-01 첫 기능을 바꾼 요구)
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123'
   AND o_orderdate >= '1997-01-01';
