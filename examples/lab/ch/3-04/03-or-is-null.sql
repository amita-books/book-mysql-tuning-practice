-- 3-04 "값이 없으면 조건 무시"를 OR로 쓴 모양
SELECT o_orderkey, o_orderno, o_orderstatus, o_orderdate, o_totalprice
  FROM orders
 WHERE (17081 IS NULL OR o_custkey = 17081)
   AND (NULL IS NULL OR o_orderstatus = NULL)
   AND o_orderdate >= '1996-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 50;
