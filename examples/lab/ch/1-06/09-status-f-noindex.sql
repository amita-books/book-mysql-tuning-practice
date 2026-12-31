-- 1-06 F 상태 주문의 금액 합계: 상태 인덱스를 쓰지 말라고 하면
SELECT COUNT(*), SUM(o_totalprice)
  FROM orders IGNORE INDEX (idx_orders_status_date)
 WHERE o_orderstatus = 'F';
