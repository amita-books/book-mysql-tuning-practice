-- m3d 답안 — 값이 들어온 조건만 넣습니다
SELECT o_orderkey, o_custkey, o_orderstatus, o_orderdate
  FROM orders
 WHERE o_orderstatus = 'P'
   AND o_orderdate  >= '1995-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 20;
