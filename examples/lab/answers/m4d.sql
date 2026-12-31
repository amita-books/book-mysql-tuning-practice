-- m4d 답안 — 목록의 값도 열의 타입과 모양에 맞춥니다
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno IN ('0000000100', '0000200000', '0002999975')
 ORDER BY o_orderkey;
