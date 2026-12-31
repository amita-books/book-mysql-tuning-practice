-- 5-01 맞는 행이 없을 때: COUNT(*) > 0
SELECT COUNT(*) > 0 AS has_row
  FROM orders
 WHERE o_clerk = 'Clerk#000009999'
   AND o_orderdate >= '1997-01-01';
