-- 1-06 기본 키로 주문 한 건 찾기
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderkey = 1234567;
