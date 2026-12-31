-- 1-07 기본 키로 한 건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderkey = 1234567;
