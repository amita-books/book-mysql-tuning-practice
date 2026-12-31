-- 1-01 금액이 가장 큰 주문 다섯 건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 ORDER BY o_totalprice DESC
 LIMIT 5;
