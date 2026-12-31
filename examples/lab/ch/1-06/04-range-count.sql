-- 1-06 날짜 인덱스로 범위 찾기: 1996년 3월 주문 수
SELECT COUNT(*)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
