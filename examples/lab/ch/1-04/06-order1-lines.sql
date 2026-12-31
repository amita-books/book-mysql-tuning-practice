-- 1-04 주문 1번을 주문 줄과 이으면
SELECT o.o_orderkey, o.o_totalprice, l.l_linenumber, l.l_quantity
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderkey = 1
 ORDER BY l.l_linenumber;
