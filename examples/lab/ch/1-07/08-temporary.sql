-- 1-07 담당자별 주문 수
SELECT o_clerk, COUNT(*)
  FROM orders
 GROUP BY o_clerk;
