-- m5b 고치기 전 — 상태 P 주문의 주문 키와 주문일 목록 (화면은 두 열만 씀)
SELECT *
  FROM orders
 WHERE o_orderstatus = 'P'
 ORDER BY o_orderdate, o_orderkey;
