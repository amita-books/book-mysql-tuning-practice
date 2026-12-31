-- e1 답안 — 들어온 칸만 넣고(3-04), 값은 열의 모양대로(3-02)
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate
  FROM orders
 WHERE o_orderno = '0000123456';
