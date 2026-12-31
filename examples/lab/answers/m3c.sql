-- m3c 답안 — 갈래마다 자기 인덱스로 찾고 UNION으로 합칩니다
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_phone = '25-989-741-2988'
UNION
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0000000007'
 ORDER BY o_orderkey;
