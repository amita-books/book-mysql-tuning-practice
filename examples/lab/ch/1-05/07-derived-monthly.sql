-- 1-05 1996년 월별 주문 수에서 9,600건이 넘는 달
SELECT ym, orders_n
  FROM (SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym, COUNT(*) AS orders_n
          FROM orders
         WHERE o_orderdate >= '1996-01-01' AND o_orderdate < '1997-01-01'
         GROUP BY ym) AS monthly
 WHERE orders_n > 9600
 ORDER BY ym;
