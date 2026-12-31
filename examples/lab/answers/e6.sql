-- e6 답안 — 고칠 필요가 없습니다 (고객 번호가 주문 쪽으로 넘어가 19건만 읽음)
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_name
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_custkey = 7
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
