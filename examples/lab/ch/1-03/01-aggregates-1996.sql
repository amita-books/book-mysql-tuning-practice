-- 1-03 1996년 주문: 건수 · 합계 · 평균 · 가장 이른 날 · 가장 늦은 날
SELECT COUNT(*), SUM(o_totalprice), AVG(o_totalprice),
       MIN(o_orderdate), MAX(o_orderdate)
  FROM orders
 WHERE o_orderdate >= '1996-01-01' AND o_orderdate < '1997-01-01';
