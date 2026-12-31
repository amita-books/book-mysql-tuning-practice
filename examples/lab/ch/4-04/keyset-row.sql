-- 4-04 키셋을 행 값 비교로 쓴 경우
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 WHERE (o_orderdate, o_orderkey) < ('1994-03-16', 1037413)
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 20;
