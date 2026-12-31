-- e2 고치기 전 — 고객 17081의 최근 주문 10건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey = 17081
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 10;
