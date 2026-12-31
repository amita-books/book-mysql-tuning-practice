-- 1-06 같은 범위에서 금액 합계: 인덱스에 없는 열이 필요하다
SELECT SUM(o_totalprice)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
