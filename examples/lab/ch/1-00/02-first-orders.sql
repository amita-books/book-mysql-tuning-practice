-- 1-00 두 번째 쿼리: 주문 다섯 건만 보기
SELECT o_orderkey, o_custkey, o_orderdate, o_totalprice
  FROM orders
 LIMIT 5;
