-- 4-04 최근 주문 목록의 100번째 페이지 (OFFSET 1980)
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 1980, 20;
