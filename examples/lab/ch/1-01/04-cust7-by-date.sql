-- 1-01 고객 7번의 주문을 날짜순으로
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey = 7
 ORDER BY o_orderdate;
