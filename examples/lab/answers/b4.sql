-- b4 — 1부 확인 문제 4
-- 요구: 1997년 주문 금액 합계가 가장 컸던 달과 그 합계를 보여 주세요.
SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym, SUM(o_totalprice) AS amount
  FROM orders
 WHERE o_orderdate >= '1997-01-01' AND o_orderdate < '1998-01-01'
 GROUP BY ym
 ORDER BY amount DESC
 LIMIT 1;
