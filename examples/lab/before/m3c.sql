-- m3c 고치기 전 — 전화번호나 주문번호로 주문 찾기
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_phone = '25-989-741-2988'
    OR o.o_orderno = '0000000007'
 ORDER BY o.o_orderkey;
