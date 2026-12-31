-- m5d 고치기 전 — 연도별 주문 수에서 1997년만
SELECT YEAR(o_orderdate) AS yr, COUNT(*) AS orders_n
  FROM orders
 GROUP BY yr
HAVING yr = 1997;
