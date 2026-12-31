-- 1-06 인덱스가 없는 열로 찾기: 담당자 123번의 주문 수
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123';
