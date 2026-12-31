-- m3d 고치기 전 — 검색 화면: 상태 P, 고객 번호는 비움, 1995년부터, 최근 20건
SELECT o_orderkey, o_custkey, o_orderstatus, o_orderdate
  FROM orders
 WHERE o_orderstatus = COALESCE('P', o_orderstatus)
   AND o_custkey     = COALESCE(NULL, o_custkey)
   AND o_orderdate  >= '1995-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 20;
