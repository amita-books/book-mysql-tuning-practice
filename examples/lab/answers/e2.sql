-- e2 답안 — 고칠 필요가 없습니다 (고객 · 주문일 인덱스를 거꾸로 10건)
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey = 17081
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 10;
