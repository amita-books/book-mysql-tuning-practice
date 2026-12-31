-- 4-04 최근 주문 목록의 400번째 페이지 (OFFSET 7980)
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 7980, 20;
