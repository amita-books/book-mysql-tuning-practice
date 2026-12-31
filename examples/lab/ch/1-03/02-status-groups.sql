-- 1-03 주문 상태별 건수
SELECT o_orderstatus, COUNT(*)
  FROM orders
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
