-- 1-06 많은 값으로 찾기: F 상태 주문의 금액 합계
SELECT COUNT(*), SUM(o_totalprice)
  FROM orders
 WHERE o_orderstatus = 'F';
