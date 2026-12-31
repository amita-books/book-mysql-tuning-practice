-- m3a 답안 — 날짜 열을 글자로 바꾸지 않고 범위로 씁니다
SELECT o_orderstatus, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate >= '1995-06-01'
   AND o_orderdate <  '1995-07-01'
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
