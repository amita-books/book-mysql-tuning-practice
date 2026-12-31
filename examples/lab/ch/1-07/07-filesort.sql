-- 1-07 금액이 가장 큰 주문 다섯 건
SELECT o_orderkey, o_totalprice
  FROM orders
 ORDER BY o_totalprice DESC
 LIMIT 5;
