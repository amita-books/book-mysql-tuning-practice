-- 4-04 최근 주문 목록의 1번째 페이지 (OFFSET 0)
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 0, 20;
