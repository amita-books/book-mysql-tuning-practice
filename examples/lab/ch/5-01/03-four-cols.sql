-- 5-01 인덱스에 없는 열(o_totalprice)을 하나 더 고른 경우
SELECT o_orderkey, o_custkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey BETWEEN 1 AND 15000
   AND o_orderdate >= '1997-01-01'
 ORDER BY o_custkey, o_orderdate, o_orderkey;
