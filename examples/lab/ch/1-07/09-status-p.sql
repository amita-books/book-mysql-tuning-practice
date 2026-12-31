-- 1-07 P 상태 주문의 금액 합계 (1-06 7절과 같은 쿼리)
SELECT COUNT(*), SUM(o_totalprice)
  FROM orders
 WHERE o_orderstatus = 'P';
