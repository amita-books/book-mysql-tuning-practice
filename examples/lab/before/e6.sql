-- e6 고치기 전 — 고객 7번의 최근 주문 20건과 고객 이름
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_name
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_custkey = 7
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
