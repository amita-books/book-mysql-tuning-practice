-- m3a 고치기 전 — 1995년 6월 주문의 상태별 건수
SELECT o_orderstatus, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate LIKE '1995-06-%'
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
