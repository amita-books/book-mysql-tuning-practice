-- 1-07 인덱스가 없는 열
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123';
