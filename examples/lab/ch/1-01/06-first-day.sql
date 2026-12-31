-- 1-01 가장 이른 날짜의 주문 세 건 (같은 날짜가 많다)
SELECT o_orderkey, o_orderdate
  FROM orders
 ORDER BY o_orderdate
 LIMIT 3;
