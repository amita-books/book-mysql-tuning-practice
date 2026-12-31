-- 1-01 같은 날짜면 주문 키 순으로: 결과가 하나로 정해진다
SELECT o_orderkey, o_orderdate
  FROM orders
 ORDER BY o_orderdate, o_orderkey
 LIMIT 3;
