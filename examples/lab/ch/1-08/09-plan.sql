-- 1-08 문제 9: 이 쿼리의 실행 계획을 예측해 보세요
SELECT o_orderkey, o_totalprice
  FROM orders
 WHERE o_orderdate >= '1997-01-01'
 ORDER BY o_totalprice DESC
 LIMIT 10;
