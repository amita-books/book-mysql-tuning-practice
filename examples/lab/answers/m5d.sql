-- m5d 답안 — 묶기 전에, 가공하지 않은 날짜 범위로 거릅니다
SELECT YEAR(o_orderdate) AS yr, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate >= '1997-01-01'
   AND o_orderdate <  '1998-01-01'
 GROUP BY yr;
